package editor.action.customer;

import editor.action.Action;
import editor.dao.*;
import mybatis.vo.*;
import mybatis.vo.CommExtVO; // Added this import

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.Collections;
import java.util.List;

// 상품의 상세정보를 DB에 가져와 비즈니스 로직을 수행할 액션클래스
public class ProductDetailAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        //클릭한 상품의 idx가지고 상품 상세보기
        String pd_idx = request.getParameter("pd_idx");
        String size = request.getParameter("size");

        System.out.println("[ProductDetailAction] START pd_idx=" + pd_idx + ", size=" + size);

        // 상품 정보 가져오기
        ProductsVO itemList = ProductsDAO.getItem(pd_idx);

        // 재고 정보 가져오기
        List<StockVO> stockList = ProductsDAO.getStockList(pd_idx);

        // 카테고리 정보 가져오기
        List<CategoryVO> categoryList = CategoryDAO.geAlltCT();

        // 해당 정보의 리뷰 가져오기
        List<CommExtVO> reviewList = CommDAO.getProductComm(pd_idx,0); // Changed CommVO to CommExtVO
        List<CommExtVO> qaList = CommDAO.getProductComm(pd_idx,1); // Changed CommVO to CommExtVO


        // 사이즈 (중복제거)
        List<String> sizeList = ProductsDAO.findDistinctSizes(pd_idx);

        // 상품의 총 누적 판매량
        String totalSoldCount = OrdersItemDAO.sumSoldQtyByProduct(pd_idx);

        // 상품의 색상 조회를 위한 List
        List<String> colorList = (size != null && !size.isEmpty())
                ? ProductsDAO.findColorsBySize(pd_idx, size) : Collections.emptyList();
        System.out.println("[ProductDetailAction] sizeList=" + sizeList);
        System.out.println("[ProductDetailAction] colorList=" + colorList);


        // --- 찜 상태 확인 로직 추가 ---
        boolean isWished = false;
        Object mb_idx_obj = request.getSession().getAttribute("mb_idx");
        if (mb_idx_obj != null) {
            String mb_idx = String.valueOf(mb_idx_obj);
            if (!mb_idx.isEmpty() && pd_idx != null && !pd_idx.isEmpty()) {
                isWished = WishlistDAO.isWished(mb_idx, pd_idx);
            }
        }
        request.setAttribute("isWished", isWished);

        request.setAttribute("contentPage", "/Product/ProductDetail.jsp");
        request.setAttribute("cvo", categoryList);
        request.setAttribute("pvo", itemList);
        request.setAttribute("stockList", stockList); // stockList 추가
        request.setAttribute("reviewList", reviewList);
        request.setAttribute("qaList", qaList);
        request.setAttribute("sizeList", sizeList);
        request.setAttribute("colorList", colorList);
        request.setAttribute("totalSoldCount", totalSoldCount);
        request.setAttribute("pd_idx", pd_idx);

        System.out.println("[ProductDetailAction] END -> /Product/ProductDetail.jsp");


        return "/Product/ProductDetail.jsp";
    }
}
