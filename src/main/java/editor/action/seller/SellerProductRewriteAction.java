package editor.action.seller;

import com.oreilly.servlet.MultipartRequest;
import com.oreilly.servlet.multipart.DefaultFileRenamePolicy;
import editor.action.Action;
import editor.dao.CategoryDAO;
import editor.dao.ProductsDAO;
import mybatis.vo.CategoryVO;
import mybatis.vo.ProductsVO;
import mybatis.vo.StockVO;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class SellerProductRewriteAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String viewPath = null;
        String enc_type = request.getContentType();

        if (enc_type == null || enc_type.startsWith("application")) {
            // GET 요청 (수정 페이지 보여주기)
            String pd_idx = request.getParameter("pd_idx");

            // 상품 정보 가져오기
            ProductsVO pvo = ProductsDAO.getItem(pd_idx);
            request.setAttribute("pvo", pvo);

            // 재고 정보 가져오기
            List<StockVO> stockList = ProductsDAO.getStockList(pd_idx);
            request.setAttribute("stockList", stockList);

            // 카테고리 정보 가져오기
            List<CategoryVO> cvo = CategoryDAO.geAlltCT();
            request.setAttribute("cvo", cvo);

            request.setAttribute("contentPage", "/seller/products_rewrite.jsp");
            viewPath = "/seller/Seller_dashboard.jsp";

        } else if (enc_type.startsWith("multipart")) {
            // POST 요청 (수정 내용 저장)
            try {
                ServletContext application = request.getServletContext();
                String realPath = application.getRealPath("/product_img");

                MultipartRequest mr = new MultipartRequest(request, realPath, 1024 * 1024 * 5, "utf-8", new DefaultFileRenamePolicy());

                String idx = mr.getParameter("idx");
                String bname = mr.getParameter("bname");
                String name = mr.getParameter("name");
                String price = mr.getParameter("price");
                String content = mr.getParameter("content");
                String category = mr.getParameter("subCategory");

                File f = mr.getFile("file");
                String fname = (f != null) ? f.getName() : mr.getParameter("existing_fname");

                // 1. 상품 정보 업데이트
                int updateCount = ProductsDAO.update(idx, bname, name, price, content, category, fname);
                System.out.println("ProductsDAO.update returned: " + updateCount);

                // 2. 기존 재고 정보 삭제
                ProductsDAO.deleteStock(idx);

                // 3. 새로운 재고 정보 추가
                String[] st_labels = mr.getParameterValues("st_label");
                String[] st_colors = mr.getParameterValues("st_color");
                String[] st_stocks = mr.getParameterValues("st_stock");

                if (st_labels != null && st_colors != null && st_stocks != null) {
                    List<StockVO> newStockList = new ArrayList<>();
                    for (int i = 0; i < st_labels.length; i++) {
                        if (st_labels[i] != null && !st_labels[i].trim().isEmpty()) {
                            StockVO svo = new StockVO();
                            svo.setPd_idx(idx);
                            svo.setSt_label(st_labels[i]);
                            svo.setSt_color(st_colors[i]);
                            svo.setSt_stock(st_stocks[i]);
                            newStockList.add(svo);
                        }
                    }
                    System.out.println("New Stock List: " + newStockList);
                    if (!newStockList.isEmpty()) {
                        ProductsDAO.addStock(newStockList);
                    }
                }

                return "/Controller?type=sellerProductView";
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return viewPath;
    }
}
