package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.MyPageDAO;
import mybatis.vo.PurchaseListVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class StyleReviewFormAction implements Action {
    //스타일리뷰 폼 들어가는창
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        Object obj = session.getAttribute("mb_idx");
        String mbIdx = (obj != null) ? String.valueOf(obj) : null;

        String oiIdx = request.getParameter("oi_idx");
        String pdIdx = request.getParameter("pd_idx"); // 필요는 없지만 받아놓기만함

        if (mbIdx == null || oiIdx == null) {
            request.setAttribute("msg", "잘못된 접근입니다.");
            return "/WEB-INF/error.jsp";
        }

        // 기존 사용 로직 재활용: 주문/리뷰 대상 조회
        PurchaseListVO target = MyPageDAO.selectReviewTarget(mbIdx, oiIdx);
        if (target == null) {
            request.setAttribute("msg", "리뷰를 작성할 수 없는 주문입니다.");
            return "/WEB-INF/error.jsp";
        }

        request.setAttribute("target", target);
        return "/MyPage/MyWriteStyleReview.jsp";
    }
}
