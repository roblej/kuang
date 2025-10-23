package editor.action.customer;

import editor.action.Action;
import editor.dao.CartDAO;
import mybatis.vo.MyCartVO;
import org.json.JSONObject;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.PrintWriter;
import java.text.NumberFormat;
import java.util.List;
import java.util.Locale;

public class DeleteCartAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        try {
            // 1) 클라이언트에서 넘어온 장바구니 행 식별자 파라미터 추출
            //    프런트에서 보내는 이름과 반드시 일치해야 함(예: cart_idx 또는 cr_idx)
            String cart_idx = request.getParameter("cart_idx");

            // (보강 권장) 파라미터 누락 시 실패 응답
            // if (cart_idx == null || cart_idx.isEmpty()) {
            //     return writeJson(response, false, "필수 파라미터(cart_idx) 누락", 0, "0");
            // }

            // 2) DAO 호출로 해당 장바구니 항목 삭제
            CartDAO dao = new CartDAO();
            dao.deleteCart(cart_idx); // 내부에서 트랜잭션/커밋 처리한다고 가정

            // 3) 세션에서 현재 로그인 회원 식별자 추출 후, 최신 장바구니 재조회
            HttpSession session = request.getSession();
            String mb_idx = String.valueOf(session.getAttribute("mb_idx"));

            List<MyCartVO> cartList = dao.getCartWithProduct(mb_idx);
            session.setAttribute("cartList", cartList); // 뷰에서 즉시 반영될 수 있도록 세션 갱신

            // 4) 장바구니 총 수량/총 금액 재계산
            int totalItems = 0;
            long totalPrice = 0L;
            for (MyCartVO item : cartList) {
                // VO 내부 타입이 Number일 수 있으니 안전하게 캐스팅
                int qty = ((Number) item.getCr_quantity()).intValue();
                long price = ((Number) item.getPd_price()).longValue();

                totalItems += qty;
                totalPrice += qty * price;
            }

            // 5) JSON 응답 구성 (표시는 3자리 콤마 포맷)
            JSONObject json = new JSONObject();
            json.put("success", true);
            json.put("totalItems", totalItems);
            json.put("totalPrice",
                    NumberFormat.getNumberInstance(Locale.KOREA).format(totalPrice));

            // 6) 응답 전송 (AJAX 엔드포인트 → 뷰 포워딩 없음)
            response.setContentType("application/json;charset=UTF-8");
            PrintWriter out = response.getWriter();
            out.print(json.toString());
            return ""; // JSON을 바로 썼으므로 뷰 경로는 빈 문자열 반환

        } catch (Exception e) {
            e.printStackTrace();

            // 예외 발생 시 실패 JSON 응답
            try {
                JSONObject json = new JSONObject();
                json.put("success", false);
                json.put("message", "장바구니 항목 삭제 중 오류 발생");

                response.setContentType("application/json;charset=UTF-8");
                PrintWriter out = response.getWriter();
                out.print(json.toString());
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            return "";
        }
    }

    // (선택) 공통 JSON 응답 헬퍼를 두고 싶으면 이렇게 분리해도 됨
    // private String writeJson(HttpServletResponse resp, boolean ok, String msg, int items, String price) throws Exception {
    //     JSONObject json = new JSONObject();
    //     json.put("success", ok);
    //     if (msg != null) json.put("message", msg);
    //     json.put("totalItems", items);
    //     json.put("totalPrice", price);
    //     resp.setContentType("application/json;charset=UTF-8");
    //     resp.getWriter().print(json.toString());
    //     return "";
    // }
}