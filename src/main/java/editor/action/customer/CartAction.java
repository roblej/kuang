package editor.action.customer;

import editor.action.Action;
import editor.dao.CartDAO;
import mybatis.vo.MyCartVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.text.NumberFormat;
import java.util.Locale;

public class CartAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // 1) 로그인 확인
        HttpSession session = request.getSession();
        Object obj = session.getAttribute("mb_idx");
        if (obj == null) {
            return "/Login/Login.jsp";
        }
        String mb_idx = String.valueOf(obj);

        // 2) 장바구니 조회
        MyCartVO[] cartList = CartDAO.findMycart(mb_idx);
        if (cartList == null) cartList = new MyCartVO[0];

        // 3) 합계 계산
        int totalItems = 0;   // 총 수량
        int grandTotal = 0;  // 총 금액(원)

        for (MyCartVO item : cartList) {
            if (item == null) continue;
            int qty = item.getCr_quantity();

            // 라인 합계: totalPrice가 있으면 그대로 사용, 없으면 unitPrice * qty로 계산
            int lineTotal = 0;
            if (item.getTotalPrice() != 0) {
                lineTotal += item.getTotalPrice();
            } else { // 총 가격이 없다면?
                // 재고 * 품목의 가격을 곱해서 표시한다.
                lineTotal = (item.getPd_price() != 0 ? item.getPd_price() : 0) * qty;
            }

            // 장바구니 합산 가격과 개수
            totalItems += qty;
            grandTotal += lineTotal;
        } // for의 끝


        // 5) 뷰에 전달
        request.setAttribute("cartList", cartList); // 장바구니 품목 리스트
        request.setAttribute("totalItems", totalItems); // 장바구니 물건들의 총 개수
        request.setAttribute("totalPriceRaw", grandTotal); // 장바구니 물건들의 총 가격

        return "/Cart/cart.jsp";
    }
}