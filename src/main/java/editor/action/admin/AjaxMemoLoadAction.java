package editor.action.admin;

import editor.action.Action;
import editor.dao.MemoDAO;
import javax.servlet.http.*;
import java.io.PrintWriter;

public class AjaxMemoLoadAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String mb_idx = request.getParameter("mb_idx");

        String memo = MemoDAO.getMemoByMbIdx(mb_idx);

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
