package editor.action.admin;

import editor.action.Action;
import editor.dao.AdminDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

public class AjaxAdminInsertAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String name = request.getParameter("ad_name");
        String id = request.getParameter("ad_id");
        String pwd = request.getParameter("ad_pwd");
        String rank = request.getParameter("ad_rank");
        String brand = request.getParameter("ad_brand_name");
        String status = request.getParameter("ad_status");

        Map<String, String> map = new HashMap<>();
        map.put("ad_name", name);
        map.put("ad_id", id);
        map.put("ad_pwd", pwd);
        map.put("ad_rank", rank);
        map.put("ad_brand_name", brand);
        map.put("ad_status", status);


        int result = AdminDAO.insertAdmin(map);  // DAO 연결

        // 성공 여부에 따라 처리
        response.setContentType("text/plain;charset=UTF-8");
        try {
            //삼항연산자
            response.getWriter().print(result > 0 ? "success" : "fail");
            System.out.println("meberINSErt Suceess!!!!!!!");
        } catch (IOException e) {
            e.printStackTrace();
        }

        return null; // 비동기라 viewjsp 없음
    }
}
