package editor.action.admin;

import editor.action.Action;
import editor.dao.MembersDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

public class AjaxMemberInsertAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        //먼저 받아오고
        String name = request.getParameter("mb_name");
        String id = request.getParameter("mb_id");
        String pwd = request.getParameter("mb_pwd");
        String gender = request.getParameter("mb_gender");
        String email = request.getParameter("mb_email");
        String phone = request.getParameter("mb_phone");
        String rank = request.getParameter("mb_rank");
        String birth = request.getParameter("mb_birth");
        String status = request.getParameter("mb_status");
        String regdate = request.getParameter("mb_reg_date");

        //map에 넣기
        Map<String, String> map = new HashMap<>();
        map.put("mb_name", name);
        map.put("mb_id", id);
        map.put("mb_pwd", pwd);
        map.put("mb_gender", gender);
        map.put("mb_email", email);
        map.put("mb_phone", phone);
        map.put("mb_rank", rank);
        map.put("mb_birth", birth);
        map.put("mb_status", status);
        map.put("mb_reg_date", regdate);

        int result = MembersDAO.insertMember(map);  // DAO 연결

        // 성공 여부에 따라 처리
        response.setContentType("text/plain;charset=UTF-8");
        try {
            //삼항연산자
            response.getWriter().print(result > 0 ? "success" : "fail");
        } catch (IOException e) {
            e.printStackTrace();
        }

        return null; // 비동기라 viewjsp 없음
    }
}

