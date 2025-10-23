package editor.action.admin;

import editor.action.Action;
import editor.dao.CommDAO;
import editor.dao.RecommDAO;
import editor.util.Paging;
import mybatis.vo.AdminVO;
import mybatis.vo.CommWithProductVO;
import mybatis.vo.RecommVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class onetomanageAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");

        // 1. 파라미터 가져오기
        String searchType = request.getParameter("searchType");
        if (searchType == null || searchType.equals("")) {
            searchType = "20";
        }

        // 2. 페이징 객체 생성 및 설정
        int pageSize = 4; // 페이지당 보여줄 댓글 수
        int pagePerBlock = 10; // 블록당 보여줄 페이지 수
        Paging paging = new Paging(pageSize, pagePerBlock);

        // 검색 조건 맵 생성 (totalCount용)
        Map<String, Object> countMap = new HashMap<>();
        countMap.put("searchType", searchType);

        // 전체 게시물 수 설정
        int totalCount = CommDAO.OnetogetTotalCount(countMap);
        paging.setTotalCount(totalCount);

        // 현재 페이지 설정
        String cPage = request.getParameter("page");
        if (cPage != null && cPage.matches("\\d+")) {
            paging.setNowPage(Integer.parseInt(cPage));
        } else {
            paging.setNowPage(1); // 기본값 1페이지
        }


        // 3. DAO에 페이징 정보 전달하여 데이터 가져오기
        Map<String, Object> map = new HashMap<>();
        map.put("searchType", searchType);
        map.put("start", paging.getBegin());
        map.put("pageSize", paging.getNumPerPage());

        // 원본 댓글 목록 가져오기
        List<CommWithProductVO> commList = CommDAO.getOneto(map);

        // 답글 목록 가져오기 (답글은 현재 페이징과 무관하게 모두 가져옴)
        List<RecommVO> recommList = RecommDAO.getRecommOneto(countMap);

        // 답글을 원본 댓글 ID 기준으로 맵으로 가공
        Map<String, List<RecommVO>> recommMap = new HashMap<>();
        for (RecommVO recomm : recommList) {
            String parentIdx = recomm.getRc_cm_idx();
            recommMap.computeIfAbsent(parentIdx, k -> new ArrayList<>()).add(recomm);
        }

        // 4. JSP로 데이터 전달
        request.setAttribute("paging", paging); // 페이징 객체
        request.setAttribute("commList", commList);
        request.setAttribute("recommMap", recommMap);
        request.setAttribute("searchType", searchType); // 검색 조건 유지를 위해 전달

        request.setAttribute("contentPage", "/admin/Admin_oneto.jsp");
        System.out.println("왜이래");
        return "/template/Admin_template.jsp";
    }
}
