package editor.action.admin;

import editor.action.Action;
import editor.dao.RecommDAO;
import mybatis.vo.AdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

public class UpdateOnetoAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        String rc_idx = request.getParameter("rc_idx");
        String type2 = request.getParameter("type2");
        String content = request.getParameter("oneto_content");
        String searchType = request.getParameter("searchType");
        String page = request.getParameter("page"); // page 파라미터 추가
        System.out.println(rc_idx);
        System.out.println(type2);
        System.out.println(content);

        if(admin == null){
            return "login.jsp";
        }else{
            Map<String, Object> map = new HashMap<>();
            map.put("rc_idx", rc_idx);
            map.put("rc_comment", content);
            map.put("type2",type2);
            if(rc_idx != null){
                int cnt = RecommDAO.updateRecomm(map);
                System.out.println(cnt);
                // page 파라미터를 리다이렉트 URL에 포함
            }
        }
        String redirectUrl = "/Controller?type=onetomanage&searchType=" + searchType;
        if (page != null && !page.isEmpty()) {
            redirectUrl += "&page=" + page;
        }
        System.out.println("AddReplyAction redirecting to: " + redirectUrl);
        return redirectUrl;
    }
}
