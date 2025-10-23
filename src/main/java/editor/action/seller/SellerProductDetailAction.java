package editor.action.seller;

import editor.action.Action;
import editor.dao.CategoryDAO;
import editor.dao.ProductsDAO;
import mybatis.vo.AdminVO;
import mybatis.vo.CategoryVO;
import mybatis.vo.ProductsVO;
import mybatis.vo.StockVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.List;

public class SellerProductDetailAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        if (admin == null) {
            return "/admin/Admin_Login.jsp";
        }
        //클릭한 상품의 idx가지고 상품 상세보기
        String viewPath = "/seller/Seller_dashboard.jsp";
        String pd_idx = request.getParameter("pd_idx");

        // 상품 정보 가져오기
        ProductsVO vo = ProductsDAO.getItem(pd_idx);

        // 재고 정보 가져오기
        List<StockVO> stockList = ProductsDAO.getStockList(pd_idx);

        // 카테고리 정보 가져오기
        List<CategoryVO> cvo = CategoryDAO.geAlltCT();

        request.setAttribute("contentPage", "/seller/products_rewrite.jsp");
        request.setAttribute("cvo", cvo);
        request.setAttribute("pvo", vo);
        request.setAttribute("stockList", stockList); // stockList 추가
        return viewPath;
    }
}
