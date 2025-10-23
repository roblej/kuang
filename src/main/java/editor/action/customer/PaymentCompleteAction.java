package editor.action.customer;

import editor.action.Action;
import editor.util.SimpleEnvLoader;
import editor.dao.*;
import org.json.JSONObject;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.DataOutputStream;
import java.io.InputStreamReader;
import java.io.PrintWriter;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.List;
import mybatis.vo.OrdersVO;
import mybatis.vo.OrdersItemVO;
import mybatis.vo.AddrVO;

/**
 * PortOne(아임포트) 결제 완료 콜백을 처리하는 액션.
 * 1) 클라이언트로부터 imp_uid, merchant_uid, (선택) mb_idx 를 받는다.
 * 2) 아임포트 API 토큰 발급 → imp_uid로 결제 건 조회(상태/금액 확인).
 * 3) 서버에 저장된 주문(merchant_uid)과 금액 일치 여부 검증.
 * 4) 일치하면 주문 상태/결제 상태를 '결제완료'로 갱신하고,
 *    주문에 기록된 사용 포인트(or_point_used)를 회원에게서 차감한다.
 * 5) 장바구니 주문이었다면 장바구니를 비운다.
 *
 * ※ 변경된 흐름: CheckOutAction에서는 주문을 DB에 저장하지 않고
 *   세션에 주문 초안(CHECKOUT_DRAFT)을 저장합니다. 이 액션에서 PortOne 검증 성공 후
 *   초안으로 실제 주문/주문항목을 DB에 INSERT 하고 결제완료로 확정합니다.
 */
public class PaymentCompleteAction implements Action {

    // ⚠️ 운영에선 환경변수/설정으로 빼세요.
    private static final String IMP_API_KEY = SimpleEnvLoader.getEnv("IMP_API_KEY");
    private static final String IMP_SECRET = SimpleEnvLoader.getEnv("IMP_API_SECRET");

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        System.out.println(">>> PaymentCompleteAction 실행 시작");

        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json; charset=UTF-8");

        JSONObject out = new JSONObject();

        try (PrintWriter writer = response.getWriter()) {
            // 1) 파라미터 수집
            String impUid      = nvl(request.getParameter("imp_uid"));
            String merchantUid = nvl(request.getParameter("merchant_uid"));
            String mbIdxStr    = nvl(request.getParameter("mb_idx"));

            if (mbIdxStr.isEmpty()) {
                Object s = request.getSession(false) != null ? request.getSession(false).getAttribute("mb_idx") : null;
                if (s != null) mbIdxStr = String.valueOf(s);
            }

            if (impUid.isEmpty() || merchantUid.isEmpty()) {
                out.put("success", false).put("message", "필수 파라미터 누락(imp_uid 또는 merchant_uid).");
                writer.write(out.toString());
                return "";
            }

            Integer mbIdx = null;
            try {
                if (!mbIdxStr.isEmpty()) mbIdx = Integer.parseInt(mbIdxStr);
            } catch (NumberFormatException ignore) {
                // 로그인 없는 비회원 주문 형태라면 허용
            }

            // 2) 아임포트 토큰 발급
            String accessToken = getAccessToken();
            if (accessToken == null) {
                out.put("success", false).put("message", "아임포트 토큰 발급 실패.");
                writer.write(out.toString());
                return "";
            }

            // 3) 결제 정보 조회
            JSONObject pay = getPaymentInfo(accessToken, impUid);
            if (pay == null) {
                out.put("success", false).put("message", "결제 정보 조회 실패.");
                writer.write(out.toString());
                return "";
            }

            // 상태/금액 추출
            String payStatus = pay.optString("status", "");
            long paidAmount  = pay.optLong("amount", -1);

            if (!"paid".equalsIgnoreCase(payStatus)) {
                out.put("success", false).put("message", "결제가 완료 상태가 아닙니다. 상태=" + payStatus);
                writer.write(out.toString());
                return "";
            }
            if (paidAmount < 0) {
                out.put("success", false).put("message", "결제 금액이 유효하지 않습니다.");
                writer.write(out.toString());
                return "";
            }

            // 4) 세션에서 주문 초안 회수

            @SuppressWarnings("unchecked")
            Map<String, Object> draft = (Map<String, Object>) request.getSession(false).getAttribute("CHECKOUT_DRAFT");
            if (draft == null) {
                out.put("success", false).put("message", "주문 초안을 찾을 수 없습니다. (세션 만료)");
                writer.write(out.toString());
                return "";
            }

            String draftOrderId = String.valueOf(draft.get("orderId"));
            String draftMbIdx   = String.valueOf(draft.get("mbIdx"));
            String cpIdxDraft  = (String) draft.get("cp_idx");
            String mcIdxDraft  = (String) draft.get("mc_idx");
            int    productTotal = ((Number) draft.get("productTotal")).intValue();
            int    shippingFee  = ((Number) draft.get("shippingFee")).intValue();
            int    couponDisc   = ((Number) draft.get("couponDisc")).intValue();
            int    pointDisc    = ((Number) draft.get("pointDisc")).intValue();
            int    finalAmount  = ((Number) draft.get("finalAmount")).intValue();
            String orderName    = String.valueOf(draft.get("orderName"));
            AddrVO addr         = (AddrVO) draft.get("addr");
            String shippingMemo = (String) draft.get("shippingMemo");


            // 5) 금액/주문번호 일치 검증
            if (paidAmount != finalAmount) {
                out.put("success", false).put("message", "결제 금액 불일치(" + paidAmount + " vs " + finalAmount + ")");
                writer.write(out.toString());
                return "";
            }
            if (!draftOrderId.equals(merchantUid)) {
                out.put("success", false).put("message", "주문번호 불일치(merchant_uid mismatch)");
                writer.write(out.toString());
                return "";
            }

            // 6) 주문/항목 DB INSERT 후 결제완료 확정
            OrdersDAO ordersDAO = new OrdersDAO();
            OrdersVO order = new OrdersVO();
            order.setOr_mb_idx(draftMbIdx);
            order.setOr_total_price(String.valueOf(finalAmount));
            order.setOr_point_used(String.valueOf(pointDisc));
            order.setOr_status("0");     // 진행중
            order.setOr_pay_status("1"); // 결제완료
            order.setOr_pay_method("1"); // 카드
            order.setOr_ar_idx(addr.getAr_idx());
            order.setOr_cp_idx( (mcIdxDraft == null || mcIdxDraft.isEmpty()) ? "0" : mcIdxDraft );
            order.setOr_options((shippingMemo == null || shippingMemo.isEmpty()) ? null : shippingMemo);


            @SuppressWarnings("unchecked")
            List<OrdersItemVO> items = (List<OrdersItemVO>) draft.get("items");
            String savedOrderId = ordersDAO.createOrderWithItems(order, items);

            // ★ 쿠폰 사용 처리: 보유 쿠폰 인스턴스(mc_idx)가 있을 때만
            if (mcIdxDraft != null && !mcIdxDraft.isEmpty()) {
                // 소유자 검증 + '미사용(cp_status=0)' 인 경우에만 사용 처리
                int updated = CouponDAO.markUsedByMemberCoupon(mcIdxDraft, draftMbIdx, savedOrderId);
                if (updated != 1) {
                    // 이미 사용/불일치/만료 등 — 필요하면 로깅만
                    System.out.println("[coupon] markUsed failed for cp_idx=" + cpIdxDraft + ", mb_idx=" + draftMbIdx);
                }
            }

            // 재고 차감
            try {
                StockDAO.getInstance().decreaseStockByOrder(savedOrderId);
            } catch (Exception se) { se.printStackTrace(); }

            // 포인트 차감
            try {
                if (mbIdx != null && pointDisc > 0) {
                    MembersPointDAO.deductPoint(String.valueOf(mbIdx), pointDisc);
                }
            } catch (Exception pe) { pe.printStackTrace(); }

            // 장바구니 비우기
            if (mbIdx != null) {
                new CartDAO().deleteAllCartItems(mbIdx);
            }

            // 7) 세션 초안 제거
            try { request.getSession(false).removeAttribute("CHECKOUT_DRAFT"); } catch (Exception ignore) {}

            // 8) 성공 응답
            out.put("success", true).put("orderId", savedOrderId);
            writer.write(out.toString());
            return "";

        } catch (Exception e) {
            e.printStackTrace();
            try {
                JSONObject fail = new JSONObject()
                        .put("success", false)
                        .put("message", "서버 오류가 발생했습니다.");
                response.getWriter().write(fail.toString());
            } catch (Exception ignore) {}
            return "";
        }
    }

    // ================== Private Helpers ==================

    private static String nvl(String s) {
        return s == null ? "" : s.trim();
    }

    private String getAccessToken() throws Exception {
        URL url = new URL("https://api.iamport.kr/users/getToken");
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setConnectTimeout(5000);
        conn.setReadTimeout(5000);
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setDoOutput(true);

        JSONObject json = new JSONObject();
        json.put("imp_key", IMP_API_KEY);
        json.put("imp_secret", IMP_SECRET);

        byte[] body = json.toString().getBytes(StandardCharsets.UTF_8);
        try (DataOutputStream dos = new DataOutputStream(conn.getOutputStream())) {
            dos.write(body);
        }

        if (conn.getResponseCode() == 200) {
            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                StringBuilder sb = new StringBuilder();
                for (String line; (line = br.readLine()) != null; ) sb.append(line);
                JSONObject res = new JSONObject(sb.toString());
                JSONObject data = res.optJSONObject("response");
                return data != null ? data.optString("access_token", null) : null;
            }
        }
        return null;
    }

    private JSONObject getPaymentInfo(String accessToken, String impUid) throws Exception {
        URL url = new URL("https://api.iamport.kr/payments/" + impUid);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setConnectTimeout(5000);
        conn.setReadTimeout(5000);
        conn.setRequestMethod("GET");
        conn.setRequestProperty("Authorization", accessToken);
        conn.setRequestProperty("Content-Type", "application/json");

        if (conn.getResponseCode() == 200) {
            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                StringBuilder sb = new StringBuilder();
                for (String line; (line = br.readLine()) != null; ) sb.append(line);
                JSONObject res = new JSONObject(sb.toString());
                return res.optJSONObject("response");
            }
        }
        return null;
    }
}