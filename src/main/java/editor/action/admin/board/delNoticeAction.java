package editor.action.admin.board;

import editor.action.Action;
import editor.dao.BoardDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.Arrays;

public class delNoticeAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String bd_ids= request.getParameter("bd_ids");// idx값 받아옴
//        유효성 검사
        if (bd_ids !=null && !bd_ids.isEmpty()){
            String[] bd_idList = bd_ids.split(",");
            BoardDAO.delNotice(bd_idList);
            System.out.println("deleteNotice(pos:DelNotice.action)"+ Arrays.toString(bd_idList));
        }
        return null; //AJAX라 null값반환해야함 응답만
    }
}
