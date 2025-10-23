// editor.action.customer.account.FindAccountPageAction
package editor.action.customer.account;

import editor.action.Action;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class FindAccountPageAction implements Action {
    @Override
    public String execute(HttpServletRequest req, HttpServletResponse res) {
        // 탭 초기값 등 필요하면 세팅
        String tab = req.getParameter("tab");
        if (tab == null) {
            tab = "id";
        }
        req.setAttribute("tab", tab);   // ← 항상 attribute로 세팅
        return "/Login/FindAccount.jsp";
    }
}