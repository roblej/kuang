package editor.action.customer;

import com.google.gson.Gson;
import editor.action.Action;
import editor.dao.*;
import mybatis.vo.*;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.PrintWriter;
import java.util.*;

/**
 * 결제 전(PortOne 호출 전) 서버에서 주문 초안을 생성하고
 * 결제창에 넣을 정보(orderId, amount, orderName, buyerInfo)를 내려준다.
 *
 * 요청 파라미터:
 *   - source = "cart" | "buyNow"
 *   - (buyNow일 때만) pd_idx, size, color, qty
 *   ar_idx: 사용자가 드롭다운에서 고른 배송지 PK(미전달 시 기본배송지)
 *   - (선택) shipping_memo: 배송 요청사항(선택)
 * 응답(JSON):
 *   { success, message?, orderId, amount, orderName, buyerInfo{email,name,tel,addr,postcode} }
 */
public class CheckOutAction implements Action {

    // 상단 유틸 근처에 추가
    private static int parseIntLoose(Object v) {
        if (v == null) return 0;
        String s = String.valueOf(v).replaceAll("[^\\d-]", ""); // 숫자 외 제거("10,000" -> "10000")
        if (s.isEmpty()) return 0;
        try { return Integer.parseInt(s); } catch (Exception e) { return 0; }
    }

    private static final String DRAFT_KEY = "CHECKOUT_DRAFT";

    /** 간단한 주문번호 생성기(예: ORD-20250825-<mb_idx>-<난수>) */
    private static String generateOrderId(String mbIdx) {
        String ymd = new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date());
        int rnd = (int)(Math.random() * 1_000_000);
        return "ORD-" + ymd + "-" + mbIdx + "-" + String.format("%06d", rnd);
    }


    private static final Gson gson = new Gson();

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        response.setContentType("application/json; charset=UTF-8");

        Map<String, Object> res = new HashMap<>();
        try (PrintWriter out = response.getWriter()) {
            // 1) 로그인 확인
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("mb_idx") == null) {
                res.put("success", false);
                res.put("message", "로그인이 필요합니다.");
                out.print(gson.toJson(res));
                return null;
            }
            String mbIdx = String.valueOf(session.getAttribute("mb_idx"));

            // 2) 구매 경로 분기값 정규화 (여러 키 지원)
            String rawType = firstNonBlank(request,
                    "purchase_type", "purchaseType", "purchaseMode", "source");
            String mode = (rawType == null ? "CART" : rawType).trim().toUpperCase(); // DIRECT 또는 BUYNOW 면 즉시구매로 인정
            boolean isDirect = "DIRECT".equals(mode) || "BUYNOW".equals(mode);

            // 3) 주문 생성에 필요한 라인아이템 구성
            List<OrdersItemVO> items = new ArrayList<>();
            int totalAmount = 0;
            String orderName;

            if (isDirect) {
                // 즉시구매 파라미터: 여러 이름 지원
                String pdIdx = firstNonBlank(request, "direct_pd_idx", "pd_idx");
                String size  = firstNonBlank(request, "direct_size",   "size", "sizeLabel");
                String color = firstNonBlank(request, "direct_color",  "color", "colorLabel");
                String qty   = firstNonBlank(request, "direct_qty",    "qty", "quantity");

                if (isBlank(pdIdx) || isBlank(size) || isBlank(color) || isBlank(qty)) {
                    res.put("success", false);
                    res.put("message", "즉시구매 옵션이 올바르지 않습니다.");
                    out.print(gson.toJson(res));
                    return null;
                }

                int qtyInt = parseIntOr(qty, 1);

                // 상품 최신정보 조회
                ProductsVO p = ProductsDAO.getItem(pdIdx);
                if (p == null) {
                    res.put("success", false);
                    res.put("message", "상품 정보를 찾을 수 없습니다.");
                    out.print(gson.toJson(res));
                    return null;
                }
                int unitPrice = Integer.parseInt(p.getPd_price());
                totalAmount = unitPrice * qtyInt;
                orderName   = p.getPd_name();

                OrdersItemVO it = new OrdersItemVO();
                it.setOi_pd_idx(pdIdx);
                it.setOi_size(String.valueOf(qtyInt)); // 수량 → INT 컬럼
                it.setOi_label(size);                  // 의류 라벨(사이즈 문자열)
                it.setOi_color(color);
                it.setOi_status("0"); // 주문상품 상태 0(진행중) 1(완료) 2(취소)
                it.setOi_deli_status("0");
                it.setOi_deli_num(null);
                items.add(it);

            } else {
                // 장바구니 기반
                List<MyCartVO> cartRows = CartDAO.getCartWithProduct(mbIdx);
                if (cartRows == null || cartRows.isEmpty()) {
                    res.put("success", false);
                    res.put("message", "장바구니가 비어 있습니다.");
                    out.print(gson.toJson(res));
                    return null;
                }

                for (MyCartVO r : cartRows) {
                    String pdIdx    = String.valueOf(r.getPd_idx());
                    String size     = r.getCr_label();
                    String color    = r.getCr_color();
                    int unitPrice   = ((Number) r.getPd_price()).intValue();
                    int qty         = ((Number) r.getCr_quantity()).intValue();
                    totalAmount    += unitPrice * qty;

                    OrdersItemVO it = new OrdersItemVO();
                    it.setOi_pd_idx(pdIdx);
                    it.setOi_size(String.valueOf(qty));  // 수량
                    it.setOi_label(size);                // 의류 라벨
                    it.setOi_color(color);
                    it.setOi_status("0");
                    it.setOi_deli_status("0");
                    it.setOi_deli_num(null);
                    items.add(it);
                }

                String firstName = String.valueOf(cartRows.get(0).getPd_name());
                orderName = firstName + (cartRows.size() > 1 ? " 외 " + (cartRows.size() - 1) + "건" : "");
            }

            // === [금액 산정: 서버 신뢰값] ======================================
            // 상품 합계(라인아이템 누적) → 배송비/쿠폰/포인트 적용 → 최종 결제 금액 산정
            int productTotal = totalAmount;

            // 배송비 규칙 (예: 5만원 이상 무료, 아니면 3,000원)
            int shippingFee = calcShipping(productTotal);

            // 쿠폰/포인트: 클라이언트가 보낸 값은 "참고용"으로만 사용, 서버에서 캡핑/재계산
            // - 쿠폰: type(RATE|AMOUNT|2|1) + value(숫자)
            String couponTypeRaw   = firstNonBlank(request, "coupon_type", "couponType", "client_coupon_type");
            String couponValueRaw  = firstNonBlank(request, "coupon_value", "couponValue", "client_coupon_value");
            int couponDisc = calcCouponDiscount(productTotal, couponTypeRaw, parseIntOr(couponValueRaw, 0));

            // - 포인트: 사용 요청치(숫자). (상품+배송-쿠폰) + **보유 포인트 한도** 내에서만 사용
            String pointRaw = firstNonBlank(request, "usePoint", "point", "client_point_discount");

            // 회원 보유 포인트
            MembersVO buyer = MembersDAO.getMemberInfoByIdx(mbIdx);
//            int userPoint = 0;
//            if (buyer != null) {
//                try { userPoint = Integer.parseInt(String.valueOf(buyer.getMb_point())); } catch (Exception ignore) {}
//            }
            int userPoint = (buyer == null) ? 0 : parseIntLoose(buyer.getMb_point());
            System.out.println("[checkout] raw mb_point=" + (buyer==null ? "null-buyer" : buyer.getMb_point()));

            int pointRequested = parseIntOr(pointRaw, 0);
            int pointDisc = calcPointDiscount(productTotal + shippingFee - couponDisc, pointRequested, userPoint);

            // ✅ 반드시 최종금액 재계산
            int finalAmount = Math.max(0, productTotal + shippingFee - couponDisc - pointDisc);
            // 실제 멤버 포인트 차감은 PaymentCompleteAction(결제 검증 성공 후)에 수행

            System.out.printf("[checkout] pt=%d ship=%d coup=%d reqPoint=%d userPoint=%d final=%d%n",
                    productTotal, shippingFee, couponDisc, pointRequested, userPoint,
                    Math.max(0, productTotal + shippingFee - couponDisc - calcPointDiscount(productTotal + shippingFee - couponDisc, pointRequested, userPoint))
            );

            // 4) 구매자/주소 정보
            // buyer 는 위에서 조회됨

            // ★ 사용자가 고른 배송지 PK 읽기 (없으면 기본배송지로 폴백)
            String arIdxParam = firstNonBlank(request, "ar_idx", "address_id", "addressId");
            AddrVO addr = null;
            if (!isBlank(arIdxParam)) {
                // 소유자 검증까지 함께 (mb_idx != 주소소유자면 null 반환)
                addr = AddrDAO.getByIdxAndMember(arIdxParam, mbIdx);
            }
            if (addr == null) {
                addr = AddrDAO.getBuyerAddressIdx(mbIdx); // 기본배송지
            }
            if (buyer == null || addr == null) {
                res.put("success", false);
                res.put("message", "구매자 또는 배송지 정보를 확인할 수 없습니다.");
                out.print(gson.toJson(res));
                return "";
            }

            // ★ 배송 요청 메모
            String shippingMemo = firstNonBlank(request, "shipping_memo", "memo", "requestMemo");

            // 클라이언트가 보낸 쿠폰 식별자(PK)도 수집 (주문 확정 시 쿠폰 사용 업데이트용)
            String cpIdxParam = firstNonBlank(request, "cp_idx", "coupon_idx", "cpIdx");


            // 5) (변경) 주문 '초안'만 서버 세션에 저장하고 DB INSERT는 하지 않는다.
            //     - 결제 성공/검증(PaymentCompleteAction) 시점에 실제 주문을 생성한다.
            String orderId = generateOrderId(mbIdx);

            // 결제에 필요한 스냅샷을 세션에 저장(Map으로 보관)
            Map<String, Object> draft = new HashMap<>();
            draft.put("orderId", orderId);
            draft.put("mbIdx", mbIdx);
            draft.put("items", items);                 // List<OrdersItemVO>
            draft.put("productTotal", productTotal);
            draft.put("shippingFee", shippingFee);
            draft.put("couponDisc", couponDisc);
            draft.put("pointDisc", pointDisc);
            draft.put("finalAmount", finalAmount);
            draft.put("addr", addr);                   // AddrVO (기본배송지 또는 선택배송지)
            draft.put("shippingMemo", shippingMemo);   // nullable
            draft.put("orderName", orderName);
            draft.put("cp_idx", cpIdxParam);   // 쿠폰 종류 PK (nullable)

            // 세션에 저장(덮어쓰기)
            // 서버 세션에 주문 초안을 저장(무통장 입금이 없어졌음으로)
            session.setAttribute(DRAFT_KEY, draft);

            // 6) 응답 JSON
            Map<String, Object> buyerInfo = new HashMap<>();
            buyerInfo.put("email", buyer.getMb_email());
            buyerInfo.put("name", buyer.getMb_name());
            buyerInfo.put("tel", buyer.getMb_phone());
            buyerInfo.put("addr", addr.getAr_addr1());
            buyerInfo.put("postcode", addr.getAr_zip_code());

            res.put("success", true);
            res.put("orderId", orderId);
            res.put("productTotal", productTotal);
            res.put("shippingFee",  shippingFee);
            res.put("couponDisc",   couponDisc);
            res.put("pointDisc",    pointDisc);
            res.put("cp_idx", cpIdxParam);
            res.put("amount",    finalAmount);   // PortOne에 전달할 금액/
            res.put("orderName", orderName);
            res.put("buyerInfo", buyerInfo);

            out.print(gson.toJson(res));

            // 즉시구매, 장바구니 분기 디버깅용 출력문
            System.out.println("[checkout] purchase_type=" + request.getParameter("purchase_type")
                    + ", purchaseType=" + request.getParameter("purchaseType")
                    + ", purchaseMode=" + request.getParameter("purchaseMode")
                    + ", source=" + request.getParameter("source"));

            return "";

        } catch (Exception e) {
            e.printStackTrace();
            // 500 에러 JSON
            try {
                Map<String, Object> err = new HashMap<>();
                err.put("success", false);
                err.put("message", "결제 준비 중 서버 오류가 발생했습니다.");
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                response.getWriter().print(gson.toJson(err));
            } catch (Exception ignore) {}
            return null;
        }
    }

    private static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }

    private static int parseIntOr(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }

    /**
     * 여러 파라미터 이름 후보 중 첫 번째로 비어있지 않은(request.getParameter(...)가 공백이 아닌) 값을 반환한다.
     * 모두 비어있으면 null.
     */
    private static String firstNonBlank(HttpServletRequest req, String... names) {
        if (names == null) return null;
        for (String n : names) {
            if (n == null) continue;
            String v = req.getParameter(n);
            if (v != null) {
                v = v.trim();
                if (!v.isEmpty()) {
                    return v;
                }
            }
        }
        return null;
    }
    // ----------------- 금액 계산 헬퍼 -----------------

    /** 배송비 규칙: 5만원 이상 무료, 아니면 3,000원 */
    private static int calcShipping(int productTotal) {
        return productTotal >= 50_000 ? 0 : 3000;
    }

    /**
     * 쿠폰 할인 계산
     * @param productTotal 상품 합계(할인 전)
     * @param couponType   'RATE' | 'AMOUNT' | '2' | '1' (대소문자 무시). null/빈문자면 무할인
     * @param couponValue  정률이면 % 값(예: 10), 정액이면 금액(예: 3000)
     */
    private static int calcCouponDiscount(int productTotal, String couponType, int couponValue) {
        if (productTotal <= 0 || couponValue <= 0 || couponType == null) return 0;
        String t = couponType.trim().toUpperCase(Locale.ROOT);
        int disc;
        if ("RATE".equals(t) || "2".equals(t)) {
            disc = (int) Math.floor(productTotal * (couponValue / 100.0));
        } else if ("AMOUNT".equals(t) || "1".equals(t)) {
            disc = couponValue;
        } else {
            disc = 0;
        }
        return clamp(disc, 0, productTotal);
    }

    /**
     * 포인트 사용액 계산: 요청치에서 (상품+배송-쿠폰) 한도를 적용
     * @param maxBase 상품합계+배송-쿠폰 의 최대 한도
     * @param requested 요청한 포인트 사용액
     */
// 기존 2개짜리 대신 아래로 수정
    private static int calcPointDiscount(int maxBase, int requested, int userAvailable) {
        if (maxBase <= 0 || requested <= 0 || userAvailable <= 0) return 0;
        int cap = Math.min(maxBase, userAvailable); // 주문 한도 vs 보유 포인트 한도 중 작은 값
        return clamp(requested, 0, cap);
    }

    /** 정수 범위 클램프 */
    private static int clamp(int v, int lo, int hi) {
        return Math.max(lo, Math.min(hi, v));
    }
}