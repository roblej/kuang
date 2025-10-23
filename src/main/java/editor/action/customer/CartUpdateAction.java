package editor.action.customer;

import editor.action.Action;
import editor.dao.CartDAO;
import mybatis.vo.MyCartVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.PrintWriter;

/**
 * CartUpdateAction
 * - 장바구니에서 수량을 변경하거나(업데이트),
 *   0으로 만들면 해당 항목을 삭제하는 액션 클래스
 * - 요청은 AJAX로 들어오며, 응답은 JSON으로 내려줌
 */
public class CartUpdateAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // 응답을 JSON 형태로 내려주기 위한 설정
        response.setContentType("application/json; charset=UTF-8");

        try (PrintWriter out = response.getWriter()) {
            // 1) 파라미터 파싱
            // 클라이언트에서 전달한 회원번호, 상품번호, 옵션(size/color), 변경할 수량을 받음
            String mbIdxStr   = request.getParameter("mb_idx");
            String pdIdxStr   = request.getParameter("pd_idx");
            String sizeLabel  = request.getParameter("sizeLabel");
            String colorLabel = request.getParameter("colorLabel");
            String qtyStr     = request.getParameter("quantity");

            // 2) 유효성 검증
            // 필수 파라미터가 하나라도 없으면 실패 JSON 반환
            if (mbIdxStr == null || pdIdxStr == null || sizeLabel == null || colorLabel == null || qtyStr == null) {
                out.print("{\"success\":false,\"message\":\"필수값 누락\"}");
                return "";
            }

            int mbIdx, pdIdx, quantity;
            try {
                // 숫자 타입으로 변환 (문자열 → int)
                mbIdx   = Integer.parseInt(mbIdxStr);
                pdIdx   = Integer.parseInt(pdIdxStr);
                quantity= Integer.parseInt(qtyStr);
            } catch (NumberFormatException e) {
                // 파라미터 숫자 변환 실패 시
                out.print("{\"success\":false,\"message\":\"숫자 파싱 오류\"}");
                return "";
            }

            // DAO 객체 준비
            CartDAO dao = new CartDAO();

            // 3) 수량 변경 로직
            if (quantity <= 0) {
                // 수량이 0 이하라면 해당 항목 삭제 왜 안되는지 모르겟음;;
                dao.deleteCartItem(mbIdx, String.valueOf(pdIdx), sizeLabel, colorLabel);
            } else {
                // 수량 업데이트
                int updated = dao.updateQuantity(mbIdx, String.valueOf(pdIdx), sizeLabel, colorLabel, quantity);
                if (updated == 0) {
                    // 업데이트할 대상이 없으면 새 항목으로 추가
                    dao.addCartItem(mbIdx, String.valueOf(pdIdx), sizeLabel, quantity, colorLabel);
                }
            }

            // 4) 합계 재계산
            // DB에서 장바구니를 다시 불러와 전체 아이템 수량과 총 가격을 합산
            MyCartVO[] rows = CartDAO.findMycart(String.valueOf(mbIdx));
            int totalItems = 0;
            int grandTotal = 0;
            if (rows != null) {
                for (MyCartVO r : rows) {
                    totalItems += r.getCr_quantity(); // 총 수량 합계
                    // totalPrice 컬럼이 있으면 그대로 사용, 없으면 (단가 * 수량)
                    int line = r.getTotalPrice() > 0 ? r.getTotalPrice() : r.getPd_price() * r.getCr_quantity();
                    grandTotal += line;
                }
            }

            // 5) 응답 JSON 반환
            out.printf("{\"success\":true,\"totalItems\":%d,\"totalPrice\":%d}", totalItems, grandTotal);

        } catch (Exception e) {
            // 처리 중 예외 발생 시 JSON으로 오류 메시지 반환
            try {
                response.getWriter().print("{\"success\":false,\"message\":\"서버 오류\"}");
            } catch (Exception ignored) {}
        }
        // AJAX 요청 처리이므로 JSP 포워딩은 없음
        return "";
    }
}