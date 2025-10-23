package editor.action.admin;

import editor.action.Action;
import editor.dao.MembersDAO;
import mybatis.vo.MembersVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class MemberManageAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

//        페이지 처리 를 위해 번호 파라미터 받음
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

        //등급 검색을 위한 처리 한글로도 검색가능하게
        if ("mb_rank".equals(searchType)) {
            if ("브론즈".equals(searchKeyword)) {
                searchKeyword = "0";
            } else if ("실버".equals(searchKeyword)) {
                searchKeyword = "1";
            } else if ("골드".equals(searchKeyword)) {
                searchKeyword = "2";
            }
        }

        List<MembersVO> list;
        int totalCount;

        //DB에서 전체 회원 리스트 가져오기 기존의 getAllmembers는 이러면 필요 없음
        if (searchType != null && searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            list = MembersDAO.searchPagedMembers(searchType, searchKeyword, start, pageSize);
            totalCount = MembersDAO.countSearchedMembers(searchType, searchKeyword);
        } else {
            list = MembersDAO.selectPagedMembers(start, pageSize);
            totalCount = MembersDAO.countAllMembers();
        }

        //requset에 값 저장해서 jsp에 넘겨야함
        request.setAttribute("memberlist", list);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("page", page);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("searchType", searchType);
        request.setAttribute("searchKeyword", searchKeyword);

        //본문 JSP를 포함 할 수 있도록 JSP경로를 설정
        request.setAttribute("contentPage","/admin/Member_manage.jsp");
        //반환은 템플릿 jsp로 반환해야함
        return "/template/Admin_template.jsp";
    }
}
