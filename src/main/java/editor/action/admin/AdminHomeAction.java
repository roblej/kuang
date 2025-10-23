package editor.action.admin;

import editor.action.Action;
import editor.dao.MembersDAO;
import editor.dao.ProductsDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class AdminHomeAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        int mem_cnt = MembersDAO.countAllMembers();
        int rm_cnt = MembersDAO.countRecentMembers();
        int totalPrice = ProductsDAO.TotalPrice();

        request.setAttribute("mem_cnt", mem_cnt);
        request.setAttribute("rm_cnt", rm_cnt);
        request.setAttribute("totalPrice", totalPrice);
        // 관리자 대시보드 본문을 contentPage로 설정
        request.setAttribute("contentPage", "/admin/Admin_dashboard.jsp");
        // 전체 템플릿 페이지 반환
        return "/template/Admin_template.jsp";
    }
}