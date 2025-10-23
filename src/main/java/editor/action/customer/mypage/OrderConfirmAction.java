package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.MyPageDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class OrderConfirmAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        //주문 확정 Action
        /*
        oi_deli_status 배송 상태 : 2
        oi_status 주문상태 : 1
        or_status 주문서 상태 : 1
        or_pay_status 결제 상태 : 0(결제 전)인 경우에는 막아두기
        */
        String or_idx = request.getParameter("or_idx");
        MyPageDAO.or_status_update(or_idx);

        return "Controller?type=MyOrders&or_idx=" + or_idx;
    }
}
