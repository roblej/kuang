package editor.action.admin;

import editor.action.Action;
import editor.dao.AdminDAO;
import editor.dao.MembersDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.Arrays;

public class DeleteAdminAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String ids= request.getParameter("ids");// idx값 받아옴
//        유효성 검사
        if (ids !=null && !ids.isEmpty()){
            String[] idList = ids.split(",");
            AdminDAO.deleteAdmin(idList);
            System.out.println("deleteID(pos:DeleteAdmin.action)"+ Arrays.toString(idList));
        }
        return null; //AJAX라 null값반환해야함 응답만
    }
}
