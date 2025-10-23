package editor.action.customer;

import editor.action.Action;
import editor.dao.OrdersDAO;
import mybatis.vo.OrdersVO;
import mybatis.vo.OrdersItemVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * 결제 완료 후 '주문확인(완료) 페이지'로 포워드하는 액션.
 * - orderId 파라미터 유연 처리 (fallback 키 지원)
 * - 세션 사용자와 주문 소유권 검증
 * - 에러/안내 메시지를 request attribute로 전달하여 JSP에서 안전하게 랜더링
 * - 주문 금액/포인트/요청메모를 JSP에서 바로 쓰도록 attribute로도 제공
 */
public class OrderConfirmationAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // 0) 공통 포워드 대상
        final String VIEW = "/checkout/orderConfirmation.jsp";

        try {
            // 1) 파라미터 유연하게 취득
            String orderId = trimOrNull(request.getParameter("orderId"));
            if (isBlank(orderId)) orderId = trimOrNull(request.getParameter("merchant_uid"));
            if (isBlank(orderId)) orderId = trimOrNull(request.getParameter("or_idx"));

            if (isBlank(orderId)) {
                request.setAttribute("errorMessage", "주문 식별값이 전달되지 않았습니다.");
                return VIEW;
            }

            // 2) 주문 조회
            OrdersVO orderDetails = OrdersDAO.getCheckOrders(orderId);
            if (orderDetails == null) {
                request.setAttribute("errorMessage", "해당 주문을 찾을 수 없습니다. (orderId=" + orderId + ")");
                return VIEW;
            }

            // 3) 세션 소유권 검증 (보안)
            HttpSession session = request.getSession(false);
            String sessionMbIdx = (session != null) ? String.valueOf(session.getAttribute("mb_idx")) : null;
            String ownerMbIdx   = orderDetails.getOr_mb_idx(); // OrdersVO에 존재한다고 가정

            if (isBlank(sessionMbIdx)) {
                request.setAttribute("errorMessage", "로그인이 필요합니다.");
                return VIEW;
            }
            if (!sessionMbIdx.equals(ownerMbIdx)) {
                request.setAttribute("errorMessage", "접근 권한이 없습니다. 본인 주문만 확인할 수 있습니다.");
                return VIEW;
            }

            // 4) 주문상품 목록 조회 (널 안전)
            OrdersItemVO[] orderItems = OrdersDAO.getCheckOrderItems(orderId);
            if (orderItems == null) {
                orderItems = new OrdersItemVO[0];
            }

            // 4-1) 편의용 추가 정보
            request.setAttribute("orderId", orderId);
            request.setAttribute("itemsCount", orderItems.length);

            // 5) JSP에서 사용할 모델 세팅
            request.setAttribute("orderDetails", orderDetails);
            request.setAttribute("orderItems", orderItems);

            // (옵션) 자주 쓰는 필드 바로 노출
            request.setAttribute("finalAmount", orderDetails.getOr_total_price());
            request.setAttribute("pointUsed", orderDetails.getOr_point_used());
            request.setAttribute("shippingMemo", orderDetails.getOr_options());

            // (선택) 확인용 플래그/메시지
            request.setAttribute("ready", Boolean.TRUE);

            return VIEW;

        } catch (Exception e) {
            // 서버 예외 → 사용자 메시지 + 로그
            e.printStackTrace();
            request.setAttribute("errorMessage", "주문 확인 중 서버 오류가 발생했습니다. 잠시 후 다시 시도해주세요.");
            return "/checkout/orderConfirmation.jsp";
        }
    }

    // ====== 작은 유틸 ======
    private static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }
    private static String trimOrNull(String s) {
        return (s == null) ? null : s.trim();
    }
}