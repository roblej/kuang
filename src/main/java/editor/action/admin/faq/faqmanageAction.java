package editor.action.admin.faq;

import editor.action.Action;
import editor.dao.BoardDAO;
import mybatis.vo.BoardVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class faqmanageAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        int page = 1;
        String pageParam = request.getParameter("page");
        if (pageParam != null && pageParam.matches("\\d+")) {
            page = Integer.parseInt(pageParam);
        }
        //페이지당 보여줄 회원 수
        int pageSize = 10;
        int start = (page - 1) * pageSize;
        String searchType = request.getParameter("searchType");
        String searchKeyword = request.getParameter("searchKeyword");

        List<BoardVO> f_list;
        int totalCount;

        //DB에서 전체 회원 리스트 가져오기 기존의 getAllmembers는 이러면 필요 없음
        if (searchType != null && searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            f_list = BoardDAO.searchPagedfaq(searchType, searchKeyword, start, pageSize);
            totalCount = BoardDAO.countSearchedfaq(searchType, searchKeyword);
        } else {
            f_list = BoardDAO.PageFaq(start, pageSize);
            totalCount = BoardDAO.faqCount();
        }
        request.setAttribute("f_list", f_list);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("page", page);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("searchType", searchType);
        request.setAttribute("searchKeyword", searchKeyword);

        //본문 JSP를 포함 할 수 있도록 JSP경로를 설정
        request.setAttribute("contentPage","/admin/Admin_faq.jsp");
        //반환은 템플릿 jsp로 반환해야함
        return "/template/Admin_template.jsp";
    }
}
