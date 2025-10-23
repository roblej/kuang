package editor.action.seller;

import editor.action.Action;
import editor.dao.CategoryDAO;
import editor.dao.ProductsDAO;
import editor.util.Paging;
import mybatis.vo.AdminVO;
import mybatis.vo.CategoryVO;
import mybatis.vo.ProductsVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class SellerProductViewAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");

        if (admin == null) {
            return "/page/admin_login.jsp"; // 로그인되지 않았으면 로그인 페이지로
        }

        // 1. 검색 및 페이징 파라미터 받기
        String parentCategory = request.getParameter("parentCategory");
        String subCategory = request.getParameter("subCategory");
        String searchName = request.getParameter("searchName");
        String bname = admin.getAd_brand_name();

        // DAO에 전달할 파라미터 맵 생성
        Map<String, Object> map = new HashMap<>();
        map.put("bname", bname);
        map.put("parentCategory", parentCategory);
        map.put("subCategory", subCategory);
        map.put("searchName", searchName);

        // 2. 페이징 객체 생성 및 설정
        Paging paging = new Paging(4, 10); // 한 페이지에 5개 상품, 한 블록에 5개 페이지

        // 검색 조건에 맞는 전체 상품 수 가져오기
        int totalCount = ProductsDAO.getSearchTotalCount(map);
        paging.setTotalCount(totalCount);

        // 현재 페이지 설정
        String cPage = request.getParameter("page");
        if (cPage != null && cPage.matches("\\d+")) {
            paging.setNowPage(Integer.parseInt(cPage));
        } else {
            paging.setNowPage(1);
        }

        // 3. 페이징 정보(begin, end)를 파라미터 맵에 추가
        map.put("begin", paging.getBegin());
        map.put("numPerPage", paging.getNumPerPage());

        // 4. 페이징 적용된 상품 목록 가져오기
        ProductsVO[] ar = ProductsDAO.searchProducts(map);
        List<CategoryVO> cvo = CategoryDAO.geAlltCT();

        // 5. request에 Paging 객체와 데이터 저장
        request.setAttribute("ar", ar);
        request.setAttribute("cvo", cvo);
        request.setAttribute("paging", paging); // 페이징 객체 추가
        request.setAttribute("contentPage", "/seller/products_view.jsp");

        return "/seller/Seller_dashboard.jsp";
    }
}
