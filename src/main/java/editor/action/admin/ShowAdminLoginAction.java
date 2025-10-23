package editor.action.admin;

import editor.action.Action;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

//그냥 로그인 페이지로 보내주는 거
public class ShowAdminLoginAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        return "/admin/Admin_Login.jsp"; // 정확한 위치
    }
}