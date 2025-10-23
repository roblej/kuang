package editor.action;

import mybatis.vo.AdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class SalesViewAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        if (admin == null) {
            return "/admin/Admin_Login.jsp";
        }
        request.setAttribute("contentPage", "/seller/sales_view.jsp");
        return "/seller/Seller_dashboard.jsp";
    }
}
