package editor.action.admin;

import editor.action.Action;
import editor.dao.MembersDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.PrintWriter;

public class AjaxMemberCheckAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        String field = request.getParameter("field"); // mb_id, mb_email, mb_phone
        String value = request.getParameter("value"); //아이디값 이메일값 폰값

        //기본적으로 false로 둠
        boolean isDuplicate = false;

        //값 들 유효성 검사
        if (field != null && value != null) {
            switch (field) {
                case "mb_id":
                    isDuplicate = MembersDAO.isDuplicateId(value);
                    break;
                case "mb_email":
                    isDuplicate = MembersDAO.isDuplicateEmail(value);
                    break;
                default:
                    break;
            }
        }

        try {
//            ajax응답 반환용 텍스트
            response.setContentType("text/plain; charset=UTF-8");
//            response.setContentType("text/plain; charset=UTF-8");
            PrintWriter out = response.getWriter();
            out.print(isDuplicate ? "DUPLICATE" : "OK");
            out.flush();
            out.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        return null; // AJAX 응답은 바로 출력하고 return null
    }
}
