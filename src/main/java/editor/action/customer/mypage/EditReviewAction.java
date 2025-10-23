package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.CommDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.Map;

public class EditReviewAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        Object mb = session.getAttribute("mb_idx");
        String mbIdx = (mb != null) ? String.valueOf(mb) : null;

        String cmIdx = request.getParameter("cm_idx");
        //위 값 받아온걸로 유효성
        if(mbIdx == null || cmIdx == null){
            request.setAttribute("msg","잘못된 접근입니다.");
            return "/WEB-INF/error.jsp";
        }

        Map<String,Object> rv = CommDAO.getReviewOwn(mbIdx, cmIdx);
        if(rv == null){
            request.setAttribute("msg","수정할 리뷰를 찾을 수 없습니다.");
            return "/WEB-INF/error.jsp";
        }
        request.setAttribute("rv", rv);
        //target이란 이름으로 저장
        request.setAttribute("target", rv);
        return "/MyPage/MyEditReview.jsp"; // 수정 jsp
    }
}
