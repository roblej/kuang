package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.CommDAO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.Map;

public class StyleReviewEditAction implements Action {

    //스타일리뷰 수정을 눌렀을때 나오는 창
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        HttpSession session = request.getSession();
        Object mb = session.getAttribute("mb_idx");
        String mbIdx = (mb != null) ? String.valueOf(mb) : null;

        String cmIdx = request.getParameter("cm_idx");
        if (mbIdx == null || cmIdx == null) {
            request.setAttribute("msg", "잘못된 접근입니다.");
            return "/WEB-INF/error.jsp";
        }

        //스타일 리뷰 검증용
        Map<String, Object> rv = CommDAO.getStyleReviewOwn(mbIdx, cmIdx);
        if (rv == null) {
            request.setAttribute("msg", "수정할 리뷰를 찾을 수 없습니다.");
            return "/WEB-INF/error.jsp";
        }


        request.setAttribute("rv", rv);
        request.setAttribute("target", rv);//기존과 거의 비슷하게 함
        return "/MyPage/MyEditStyleReview.jsp";
    }
}
