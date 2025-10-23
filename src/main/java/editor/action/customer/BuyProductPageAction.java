package editor.action.customer;

import editor.action.Action;
import editor.dao.*;
import mybatis.vo.*;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class BuyProductPageAction implements Action {

    /** 문자열 → 정수 안전 파싱 (null/공백/형식오류 → 기본값) */
    private static int toInt(String s, int def) {
        try {
            if (s == null) return def;
            String v = s.trim();
            if (v.isEmpty()) return def;
            return Integer.parseInt(v);
        } catch (Exception e) {
            return def;
        }

    }

    /** 통화/가격 문자열 → 정수 (숫자 외 문자 제거 후 파싱) */
    private static int toMoney(String s, int def) {
        try {
            if (s == null) return def;
            String v = s.replaceAll("[^\\d-]", ""); // 콤마, 원, 공백 제거
            if (v.isEmpty()) return def;
            return Integer.parseInt(v);
        } catch (Exception e) {
            return def;
        }
    }

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // 구매하기 버튼을 눌렀을 때 결제 페이지로 포워딩

        // 1) 로그인 체크
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("mb_idx") == null) {
            try {
                response.sendRedirect(request.getContextPath() + "/Login/Login.jsp");
                return "";
            } catch (Exception e) {
                e.printStackTrace();
                return "";
            }
        }
        String mb_idx = String.valueOf(session.getAttribute("mb_idx"));

        // 2) 보유 포인트 조회 (문제 시 0)
        int ownedPoint = 0;
        try {
            ownedPoint = MembersPointDAO.getPoint(mb_idx); // DAO에서 null 방어 권장
        } catch (Exception ignore) {
            ownedPoint = 0;
        }

        // 3) 필수 파라미터: 상품/수량
        String pd_idx = request.getParameter("pd_idx");
        if (pd_idx == null || pd_idx.trim().isEmpty()) {
            request.setAttribute("errorMessage", "상품 정보가 올바르지 않습니다.");
            return "/Controller?type=MainPage";
        }

        int qty = toInt(request.getParameter("qty"), 1);
        if (qty <= 0) qty = 1; // 최소 1

        // 4) 옵션
        String size  = request.getParameter("size");   // 필요 시 null 허용
        String color = request.getParameter("color");  // 필요 시 null 허용

        // 5) 재고 확인 (DAO가 size/color null 처리 가능해야 함)
        int stock = 0;
        try {
            stock = ProductsDAO.getProductsStock(pd_idx, size, color);
        } catch (Exception e) {
            stock = 0;
        }
        if (stock <= 0) {
            request.setAttribute("errorMessage", "해당 옵션의 재고가 없습니다.");
            return "/Controller?type=MainPage";
        }

        // 6) 상품 정보/가격
        ProductsVO product = ProductsDAO.getItem(pd_idx);
        if (product == null) {
            request.setAttribute("errorMessage", "상품 정보를 찾을 수 없습니다.");
            return "/Controller?type=MainPage";
        }
        // 가격은 DB가 VARCHAR일 수도 있으니 안전 파싱
        int unitPrice = toMoney(product.getPd_price(), 0);
        if (unitPrice <= 0) {
            request.setAttribute("errorMessage", "상품 가격 정보가 올바르지 않습니다.");
            return "/Controller?type=MainPage";
        }

        // 7) 금액 계산
        int productTotalPrice = unitPrice * qty;
        int shippingFee = 3000; // (원하면 5만원 이상 무료 규칙 적용 가능)

        // 포인트 입력값(없으면 0) → ① 음수 방지 ② 보유 포인트 캡
        int usePoint = Math.max(0, toInt(request.getParameter("usePoint"), 0));
        if (usePoint > ownedPoint) usePoint = ownedPoint;

        // (선택) 결제가능 한도 내 캡: 상품+배송 금액을 넘지 않도록
        int maxUsable = Math.max(0, productTotalPrice + shippingFee);
        if (usePoint > maxUsable) usePoint = maxUsable;

        int finalAmount = productTotalPrice + shippingFee - usePoint;
        if (finalAmount < 0) finalAmount = 0;

        // 8) 화면에 내려줄 주문 초안(맵)
        Map<String, Object> order = new HashMap<>();
        order.put("mb_idx", mb_idx);
        order.put("pd_idx", pd_idx);
        order.put("qty", qty);
        order.put("size", size);
        order.put("color", color);
        order.put("unitPrice", unitPrice);
        order.put("productTotalPrice", productTotalPrice);
        order.put("shippingFee", shippingFee);
        order.put("usePoint", usePoint);
        order.put("finalAmount", finalAmount);

        // 9) 부가 데이터
        ProductsVO productsInfo = product; // 이미 조회함
        AddrVO[] address = AddrDAO.getMemberAddress(mb_idx); // 배송지 목록
        MembersVO member = MembersDAO.buyerInfo(mb_idx);     // 회원정보(★ mb_point 포함되게 쿼리 확인)
        List<MyCouponVO> myCouponList = CouponDAO.myCouponList(mb_idx);

        // 10) JSP에서 사용할 값 바인딩
        request.setAttribute("order", order);
        request.setAttribute("item", productsInfo);
        request.setAttribute("address", address);
        request.setAttribute("member", member);
        request.setAttribute("myCouponList", myCouponList);

        // 결제 경로 표시(단품→DIRECT로 명시하면 orderStart.jsp에서 그대로 사용 가능)
        request.setAttribute("purchaseType", "DIRECT");

        // 11) 포워드
        return "/checkout/orderStart.jsp";
    }
}