package editor.action.admin.board;

import editor.action.Action;
import editor.dao.BoardDAO;
import editor.dao.MembersDAO;
import editor.util.Paging;
import mybatis.vo.BoardVO;
import mybatis.vo.BoardWithAdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class Admin_boardAction implements Action {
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

        List<BoardWithAdminVO> g_list;
        int totalCount;

        //DB에서 전체 회원 리스트 가져오기 기존의 getAllmembers는 이러면 필요 없음
        if (searchType != null && searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            g_list = BoardDAO.searchPagedNotice(searchType, searchKeyword, start, pageSize);
            totalCount = BoardDAO.countSearchedNotice(searchType, searchKeyword);
        } else {
            g_list = BoardDAO.getNoticePage(start, pageSize);
            totalCount = BoardDAO.getNoticeCount();
        }

        //requset에 값 저장해서 jsp에 넘겨야함
        request.setAttribute("g_list", g_list);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("page", page);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("searchType", searchType);
        request.setAttribute("searchKeyword", searchKeyword);

        //본문 JSP를 포함 할 수 있도록 JSP경로를 설정
        request.setAttribute("contentPage","/admin/Admin_board.jsp");
        //반환은 템플릿 jsp로 반환해야함
        return "/template/Admin_template.jsp";
    }
}
