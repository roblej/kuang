package editor.action.customer;

import editor.action.Action;
import editor.dao.OrdersItemDAO;
import editor.dao.ProductsDAO;
import mybatis.vo.ProductsVO;
import com.google.gson.Gson;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.PrintWriter;

public class GetProductDetailsAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        PrintWriter out = null;
        try {
            out = response.getWriter();
            String cmOiIdxStr = request.getParameter("cm_oi_idx");
            
            ProductsVO product = null;
            if (cmOiIdxStr != null && !cmOiIdxStr.isEmpty()) {
                // 1. Use cmOiIdx (which is oi_idx) to get oi_pd_idx from OrdersItemDAO
                String pdIdx = OrdersItemDAO.getPdIdxByOiIdx(cmOiIdxStr);

                // 2. Use the retrieved pdIdx to get product details from ProductsDAO
                if (pdIdx != null) {
                    product = ProductsDAO.getItem(pdIdx);
                }
            }

            Gson gson = new Gson();
            String jsonResponse = gson.toJson(product);
            out.print(jsonResponse);
            System.out.println("[GetProductDetailsAction] Returning empty string.");

        } catch (Exception e) {
            e.printStackTrace();
            // Handle error: send an error JSON response
            if (out != null) {
                out.print("{\"error\": \"Failed to retrieve product details.\"}");
            }
        } finally {
            if (out != null) {
                out.close();
            }
        }
        return ""; // Indicate that the response has been handled directly
    }
}