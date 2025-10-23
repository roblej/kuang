package editor.action.seller;

import editor.action.Action;
import editor.dao.RecommDAO;
import mybatis.vo.AdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

public class UpdateRecommAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        //판매자가 문의/리뷰/QA창에 들어온 코멘트에 대한 답글 달기

        //세션이 admin 로그인 되어 있지 않다면 로그인화면으로 돌리기
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        if (admin == null) {
            return "/admin/Admin_Login.jsp";
        } else {

            // 부모가 되는 코멘트의 인덱스를 찾고, 삭제인지 수정인지 구별(type2 = 1일때 삭제, 0일때 수정)
            // content = 새로 삽입할 답변의 내용, searchtype = 리뷰인가? Q&A인가? 문의인가? 구별
            String rc_idx = request.getParameter("rc_idx");
            String type2 = request.getParameter("type2");
            String content = request.getParameter("reply_content");
            String searchType = request.getParameter("searchType");
            String page = request.getParameter("page"); // page 파라미터 추가

            Map<String, Object> map = new HashMap<>();
            map.put("rc_idx", rc_idx);
            map.put("rc_comment", content);
            map.put("type2", type2);
            if (rc_idx != null) {
                int cnt = RecommDAO.updateRecomm(map);
            }
                // page 파라미터를 리다이렉트 URL에 포함
            String redirectUrl = "/Controller?type=orderComment&searchType=" + searchType; //넘어온 searchtype으로 돌려보내기
            if (page != null && !page.isEmpty()) {//page정보가 있다면 추가
                redirectUrl += "&page=" + page;
            }
            return redirectUrl;
        }
    }
}
