package editor.action.admin.board;

import editor.action.Action;
import editor.dao.BoardDAO;
import mybatis.vo.BoardVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class AjaxNoticeSearchAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        int bd_category = Integer.parseInt(request.getParameter("bd_category"));
        List<BoardVO> g_list = BoardDAO.searchnotice(
                request.getParameter("searchType"),
                request.getParameter("searchKeyword"),
                bd_category
        );
        System.out.println(bd_category);
        request.setAttribute("g_list", g_list);
        response.setContentType("text/html;charset=UTF-8");
        // JSP 경로 리턴
        return "/admin/notice_search_result.jsp";
    }
}
