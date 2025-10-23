package editor.action.admin;

import editor.action.Action;
import editor.dao.AdminDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.PrintWriter;

public class AjaxAdminUpdateAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String ad_idx = request.getParameter("ad_idx");
        String ad_rank = request.getParameter("ad_rank");
        String ad_status = request.getParameter("ad_status");

        if (ad_idx == null || ad_rank == null || ad_status == null) {
            System.out.println("parameter 누락됨 pos:ajaxAdminupdate");
            return null;
        }

        try {
            // 1. 기존 회원 등급/상태 수정
            int result = AdminDAO.updateAdRankAndStatus(ad_idx, ad_rank, ad_status);
//            System.out.println("수정 결과: " + result);

            // Ajax 응답 반환
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();
            out.print("OK");
            out.flush();
            out.close();

        } catch (Exception e) {
            System.out.println("회원 수정 중 예외 발생:");
            e.printStackTrace();
        }

        return null; // Ajax 응답이니 null
    }
}
