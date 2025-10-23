package editor.action.customer.Login;

import editor.action.Action;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class GoLoginAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
    String viewPath = "Login/Login.jsp";
        return viewPath;
    }

}
