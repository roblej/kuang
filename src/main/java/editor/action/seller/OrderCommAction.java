package editor.action.seller;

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

public class OrderCommAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        //로그인 상태가 아닐 시 로그인창으로
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        if (admin == null) {
            return "/admin/Admin_Login.jsp";
        }

        // 1. 파라미터 가져오기
        String bname = admin.getAd_brand_name();
        String searchType = request.getParameter("searchType");
        if (searchType == null) {
            searchType = "0"; //최초 진입 시 searchtype이 없을텐데, 그럴 때 0으로 설정해 기본 값을 설정
        }

        // 2. 페이징 객체 생성 및 설정
        int pageSize = 4; // 페이지당 보여줄 댓글 수
        int pagePerBlock = 10; // 블록당 보여줄 페이지 수
        Paging paging = new Paging(pageSize, pagePerBlock);

        // 검색 조건 맵 생성 (totalCount용)
        Map<String, Object> countMap = new HashMap<>();
        countMap.put("bname", bname);
        countMap.put("searchType", searchType);

        // 전체 게시물 수 설정
        int totalCount = CommDAO.getTotalCount(countMap);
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
        map.put("bname", bname);
        map.put("searchType", searchType);
        map.put("start", paging.getBegin());
        map.put("pageSize", paging.getNumPerPage());

        // 원본 댓글 목록 가져오기
        List<CommWithProductVO> commList = CommDAO.getComm(map);

        // 답글 목록 가져오기 (답글은 현재 페이징과 무관하게 모두 가져옴)
        List<RecommVO> recommList = RecommDAO.getRecommForBrand(countMap);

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

        request.setAttribute("contentPage", "/seller/comment_view.jsp");
        return "/seller/Seller_dashboard.jsp";
    }
}
