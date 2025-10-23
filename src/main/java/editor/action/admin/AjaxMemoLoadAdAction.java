package editor.action.admin;

import editor.action.Action;
import editor.dao.MemoDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.PrintWriter;

public class AjaxMemoLoadAdAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String ad_idx = request.getParameter("ad_idx");

        String memo = MemoDAO.getMemoByMbIdx(ad_idx);

        // 문자열 그대로 AJAX 응답으로 반환
        response.setContentType("text/plain;charset=UTF-8");

        try (PrintWriter out = response.getWriter()) {
            out.print(memo != null ? memo : "");
        } catch (Exception e) {
            e.printStackTrace();
        }

        return null; // AJAX용 응답
    }
}
