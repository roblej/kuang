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

public class SellerProductWriteAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String viewPath = null;
        String enc_type = request.getContentType();

        if (enc_type == null || enc_type.startsWith("application")) {
            List<CategoryVO> cvo = CategoryDAO.geAlltCT();
            request.setAttribute("cvo", cvo);
            request.setAttribute("contentPage", "/seller/products_write.jsp");
            viewPath = "/seller/Seller_dashboard.jsp";
        } else if (enc_type.startsWith("multipart")) {
            try {
                ServletContext application = request.getServletContext();
                String realPath = application.getRealPath("/product_img");

                MultipartRequest mr = new MultipartRequest(request, realPath, 1024 * 1024 * 5, "utf-8", new DefaultFileRenamePolicy());

                String name = mr.getParameter("name");
                String content = mr.getParameter("content");
                String category = mr.getParameter("subCategory");
                String bname = mr.getParameter("bname");
                String price = mr.getParameter("price");

                File f = mr.getFile("file");
                String fname = (f != null) ? f.getName() : null;

                // 1. 상품 정보 DB에 저장하고 pd_idx 받아오기
                Map<String, Object> productMap = ProductsDAO.add(name, price, category, fname, bname, content);
                Object generatedPdIdx = productMap.get("pd_idx");

                if (generatedPdIdx != null) {
                    String pd_idx = String.valueOf(generatedPdIdx);

                    // 2. 재고 정보 파라미터 받기
                    String[] st_labels = mr.getParameterValues("st_label");
                    String[] st_colors = mr.getParameterValues("st_color");
                    String[] st_stocks = mr.getParameterValues("st_stock");

                    if (st_labels != null && st_colors != null && st_stocks != null) {
                        List<StockVO> stockList = new ArrayList<>();
                        for (int i = 0; i < st_labels.length; i++) {
                            if (st_labels[i] != null && !st_labels[i].trim().isEmpty()) {
                                StockVO svo = new StockVO();
                                svo.setPd_idx(pd_idx);
                                svo.setSt_label(st_labels[i]);
                                svo.setSt_color(st_colors[i]);
                                svo.setSt_stock(st_stocks[i]);
                                stockList.add(svo);
                            }
                        }
                        // 3. 재고 정보 DB에 저장
                        if (!stockList.isEmpty()) {
                            ProductsDAO.addStock(stockList);
                        }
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
