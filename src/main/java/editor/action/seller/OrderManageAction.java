package editor.action.seller;

import editor.action.Action;
import editor.dao.OrdersItemDAO;
import mybatis.vo.AdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class OrderManageAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        if (admin == null) {
            return "/admin/Admin_Login.jsp";
        }
        String oi_status = request.getParameter("status");
        String or_idx = request.getParameter("or_idx");
        String oi_deli_status = request.getParameter("oi_deli_status");

        if (oi_status==null||oi_status.equals("")) {
            //출고처리할때
        String oi_deli_num = request.getParameter("oi_deli_num");
        //배송상태 업데이트
        OrdersItemDAO.updateDeliveryStatus(or_idx, oi_deli_num,admin.getAd_brand_name(),oi_deli_status);
        }else{
            //취소처리할때
            OrdersItemDAO.updateStatus(or_idx, oi_status,admin.getAd_brand_name());
        }

        return "/Controller?type=orderView";
    }
}
