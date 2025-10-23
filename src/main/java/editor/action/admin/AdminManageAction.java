package editor.action.admin;

import editor.action.Action;
import editor.dao.AdminDAO;
import mybatis.vo.AdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class AdminManageAction implements Action {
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

        //        검색을 위해 파라미터 받기
        String searchType = request.getParameter("searchType");
        String searchKeyword = request.getParameter("searchKeyword");

        //등급 검색을 위한 처리
        if ("ab_rank".equals(searchType)) {
            if ("판매자".equals(searchKeyword)) {
                searchKeyword = "0";
            } else if ("관리자".equals(searchKeyword)) {
                searchKeyword = "1";
            }
        }

        List<AdminVO> list;
        int totalCount;

        //DB에서 전체 회원 리스트 가져오기 기존의 getAllmembers는 이러면 필요 없음
        if (searchType != null && searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            list = AdminDAO.searchPagedAdmin(searchType, searchKeyword, start, pageSize);
            totalCount = AdminDAO.countSearchedAdmin(searchType, searchKeyword);
        } else {
            list = AdminDAO.PagedAdmin(start, pageSize);
            totalCount = AdminDAO.countAllAdmin();
        }

        //requset에 값 저장해서 jsp에 넘겨야함
        request.setAttribute("Adminlist", list);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("page", page);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("searchType", searchType);
        request.setAttribute("searchKeyword", searchKeyword);

        //본문 JSP를 포함 할 수 있도록 JSP경로를 설정
        request.setAttribute("contentPage","/admin/Admin_manage.jsp");
        //반환은 템플릿 jsp로 반환해야함
        return "/template/Admin_template.jsp";
    }
}

