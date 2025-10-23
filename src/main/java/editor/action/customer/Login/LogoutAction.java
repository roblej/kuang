package editor.action.customer.Login;

import editor.action.Action;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class LogoutAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // session의 내용이 없으면 null
        HttpSession session = request.getSession(false);

        if(session != null) {
            session.invalidate(); // 세션 무효화
        }
        return "MainPage/body.jsp";
    }
}
