package editor.action.customer;

import editor.action.Action;
import editor.dao.AddrDAO;
import editor.dao.CartDAO;
import editor.dao.CouponDAO;
import editor.dao.MembersDAO;
import mybatis.vo.AddrVO;
import mybatis.vo.MembersVO;
import mybatis.vo.MyCartVO;
import mybatis.vo.MyCouponVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.List;

public class CartListgoCheckoutAction implements Action {

    // 장바구니 jsp에서 orderStart.jsp로 가는 클래스(결제페이지)

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // 1) 로그인 검사
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("mb_idx") == null) {
            return "/Login/Login.jsp";
        }
        final String mbIdxStr = String.valueOf(session.getAttribute("mb_idx"));
        final int mbIdx = Integer.parseInt(mbIdxStr);

        // 2) 폼 배열 파라미터 수신 (프런트에서 name="cart_idx[]" / "qty[]" 로 보냄)
        String[] crIdxArr = request.getParameterValues("cart_idx[]");
        if (crIdxArr == null) crIdxArr = request.getParameterValues("cart_idx");
        String[] qtyArr   = request.getParameterValues("qty[]");
        if (qtyArr == null) qtyArr = request.getParameterValues("qty");

        if (crIdxArr == null || qtyArr == null || crIdxArr.length != qtyArr.length) {
            request.setAttribute("msg", "전송 데이터가 올바르지 않습니다.");
            // 장바구니로 돌려보내되, 메시지 표시
            return "/Cart/cart.jsp";
        }

        // 3) DB 반영 (행 PK 기준으로 안전하게 업데이트/삭제)
        CartDAO dao = new CartDAO();
        for (int i = 0; i < crIdxArr.length; i++) {
            final String crIdxStr = crIdxArr[i];
            final String qtyStr   = qtyArr[i];

            if (crIdxStr == null) continue;

            int crIdx;
            int qty = 0;
            try {
                crIdx = Integer.parseInt(crIdxStr);
                qty   = (qtyStr == null) ? 0 : Integer.parseInt(qtyStr);
            } catch (NumberFormatException e) {
                // 숫자 파싱 실패 시 스킵
                continue;
            }

            if (qty <= 0) {
                // 수량 0 → 행 삭제
                dao.deleteCartItemByCartIdx(mbIdx, crIdx);
            } else {
                // 수량 업데이트
                dao.updateQuantityByCartIdx(mbIdx, crIdx, qty);
            }
        }

        // 4) 결제 페이지에 뿌릴 정보 조회
        //   - 주소, 회원, 쿠폰
        AddrVO[] address = AddrDAO.getMemberAddress(mbIdxStr);
        MembersVO member = MembersDAO.buyerInfo(mbIdxStr);
        List<MyCouponVO> myCouponList = CouponDAO.myCouponList(mbIdxStr);


        //   - 최신 장바구니
        MyCartVO[] cartList = CartDAO.findMycart(mbIdxStr);

        int totalItems = 0;
        int grandTotal = 0;
        if (cartList != null) {
            for (MyCartVO row : cartList) {
                totalItems += row.getCr_quantity();
                grandTotal += row.getTotalPrice(); // 쿼리에서 (pd_price*quantity) AS totalPrice
            }
        }

        // 5) JSP로 전달
        request.setAttribute("cartList", cartList);
        request.setAttribute("totalItems", totalItems);
        request.setAttribute("totalPrice", grandTotal);
        request.setAttribute("address", address);
        request.setAttribute("member", member);
        request.setAttribute("myCouponList", myCouponList);

        request.setAttribute("purchaseType", "cart");


        // 6) 결제정보 입력 페이지로 forward
        return "/checkout/orderStart.jsp";
    }
}