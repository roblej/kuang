package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.MyPageDAO;
import mybatis.vo.CommVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class EditQnAPageAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String cmIdx = request.getParameter("cm_idx");

        if (cmIdx == null) {
            request.setAttribute("msg", "잘못된 접근입니다.");
            return "/WEB-INF/error.jsp";
        }

        // DAO에서 cm_idx로 문의 1건 가져오기
        CommVO qna = MyPageDAO.get_one_qna(cmIdx);
        if (qna == null) {
            request.setAttribute("msg", "문의내역을 찾을 수 없습니다.");
            return "/WEB-INF/error.jsp";
        }

        request.setAttribute("qna", qna); // JSP에서 사용
        return "/MyPage/EditQnA.jsp";
    }
}
