
package editor.action.customer;

import editor.action.Action;
import editor.dao.BoardDAO;
import editor.util.Paging;
import mybatis.vo.BoardVO;
import mybatis.vo.BoardWithAdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;
import java.util.stream.Collectors;

public class NoticeAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String tab = request.getParameter("tab");
        if (tab == null || tab.isEmpty()) {
            tab = "notices";
        }

        String cPage = request.getParameter("cPage");
        Paging p = new Paging(10, 5);

        if ("notices".equals(tab)) {
            int totalCount = BoardDAO.getNoticeCount();
            p.setTotalCount(totalCount);

            if (cPage == null || cPage.trim().isEmpty()) {
                p.setNowPage(1);
            } else {
                p.setNowPage(Integer.parseInt(cPage));
            }

            List<BoardWithAdminVO> noticeList = BoardDAO.getNoticePage(p.getBegin(), p.getNumPerPage());
            request.setAttribute("notices", noticeList);
        } else if ("events".equals(tab)) {
            int totalCount = BoardDAO.getEventCount();
            System.out.println(totalCount);
            p.setTotalCount(totalCount);

            if (cPage == null || cPage.trim().isEmpty()) {
                p.setNowPage(1);
            } else {
                p.setNowPage(Integer.parseInt(cPage));
            }
            System.out.println(p.getBegin()+" "+p.getNumPerPage());
            List<BoardVO> eventList = BoardDAO.getEventPage(p.getBegin(), p.getNumPerPage());
            System.out.println(eventList.size());
            request.setAttribute("events", eventList);
        }

        request.setAttribute("paging", p);
        request.setAttribute("tab", tab);

        boolean isAjax = "XMLHttpRequest".equals(request.getHeader("X-Requested-With"));

        if (isAjax) {
            return "/notice/notice_tab_content.jsp";
        } else {
            return "/notice/notice.jsp";
        }
    }
}
