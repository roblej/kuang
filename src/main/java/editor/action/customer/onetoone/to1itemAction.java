package editor.action.customer.onetoone;

import editor.action.Action;
import editor.dao.OrdersItemDAO;
import mybatis.vo.OrdersItemVO;
import org.json.JSONArray;
import org.json.JSONObject;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.PrintWriter;
import java.util.List;

public class to1itemAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        response.setContentType("application/json; charset=UTF-8");
        PrintWriter out = null;

        try {
            out = response.getWriter();
            HttpSession session = request.getSession();
            String mb_idx = (String) session.getAttribute("mb_idx");

            if (mb_idx == null) {
                JSONObject error = new JSONObject();
                error.put("status", "error");
                error.put("message", "로그인이 필요합니다.");
                out.print(error.toString());
                return "null";
            }

            // DAO의 통합된 메소드 단 한 번만 호출
            List<OrdersItemVO> orderItems = OrdersItemDAO.selectOrderedItemsWithDetails(mb_idx);

            JSONArray jsonArray = new JSONArray();

            if (orderItems != null && !orderItems.isEmpty()) {
                for (OrdersItemVO oiVO : orderItems) {
                    JSONObject jsonObject = new JSONObject();
                    // 이제 모든 정보가 OrdersItemVO에 직접 담겨 있으므로, 바로 getter를 호출합니다.
                    jsonObject.put("oi_idx", oiVO.getOi_idx());
                    jsonObject.put("or_date", oiVO.getOr_date());
                    jsonObject.put("pd_name", oiVO.getPd_name());
                    jsonObject.put("pd_idx", oiVO.getOi_pd_idx());
                    jsonObject.put("productbrand", oiVO.getPd_brand_name()); // JSP는 productbrand를 사용합니다.
                    jsonObject.put("productprice", oiVO.getPd_price()); // JSP는 productprice를 사용합니다.
                    jsonObject.put("pd_img_url", oiVO.getPd_img_url());

                    jsonArray.put(jsonObject);
                }
            }

            out.print(jsonArray.toString());

        } catch (Exception e) {
            e.printStackTrace();
            JSONObject error = new JSONObject();
            error.put("status", "error");
            error.put("message", "서버 처리 중 오류가 발생했습니다.");
            out.print(error.toString());
        } finally {
            if (out != null) {
                out.close();
            }
        }
        return null;
    }
}