package editor.action.seller;

import editor.action.Action;
import editor.dao.OrdersDAO;
import editor.dao.OrdersItemDAO;
import editor.dao.ProductsDAO;
import editor.util.Paging;
import mybatis.vo.AdminVO;
import mybatis.vo.OrdersItemVO;
import mybatis.vo.OrdersVO;
import mybatis.vo.ProductsVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.*;

public class OrderViewAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        HttpSession session = request.getSession();//그대로
//        AdminVO admin = (AdminVO) session.getAttribute("admin");
        //유효성 한번에
        AdminVO admin = (session != null) ? (AdminVO) session.getAttribute("admin") : null;

        //이거 null 일때 컨트롤러 타입으로 보내버림
        if (admin ==null){
            return "Controller?type=admin";
        }

        String bname = admin.getAd_brand_name();
        String searchType = request.getParameter("searchType");
        String deli_status = request.getParameter("deli_status"); // 배송상태 파라미터

        if (searchType == null || searchType.isEmpty()) {
            searchType = "0"; // 기본값 '진행중'
        }

            // 2. 페이징 객체 생성 및 설정
            Paging paging = new Paging(4, 10); // 페이지당 4개, 블록당 10개

            // 3. DAO에 전달할 파라미터 맵 생성
            Map<String, Object> params = new HashMap<>();
            params.put("bname", bname);
            params.put("searchType", searchType);

            // 배송상태 필터 조건 추가 (searchType이 '진행중'일 때만)
            if ("0".equals(searchType) && deli_status != null && !deli_status.isEmpty()) {
                params.put("deli_status", deli_status);
            }

            // 전체 주문 수 설정
            int totalCount = OrdersItemDAO.getTotalDistinctOrderCount(params);
            paging.setTotalCount(totalCount);

            // 현재 페이지 설정
            String cPage = request.getParameter("page");
            if (cPage != null && cPage.matches("\\d+")) {
                paging.setNowPage(Integer.parseInt(cPage));
            } else {
                paging.setNowPage(1);
            }

            // 페이징을 위한 파라미터 추가
            params.put("start", paging.getBegin());
            params.put("pageSize", paging.getNumPerPage());

            // 4. 데이터베이스에서 정보 조회
            List<String> paginatedOrderIds = OrdersItemDAO.getPaginatedOrderIds(params);

            OrdersItemVO[] ar = null;
            if (paginatedOrderIds != null && !paginatedOrderIds.isEmpty()) {
                ar = OrdersItemDAO.getOrdersItemsByOrderIds(paginatedOrderIds);
            }

            // 5. 데이터 가공
            Map<String, List<OrdersItemVO>> orderGroup = new LinkedHashMap<>();
            Map<String, OrdersVO> orderMap = new HashMap<>();
            Map<String, ProductsVO> productMap = new HashMap<>();

            if (ar != null) {
                for (OrdersItemVO item : ar) {
                    String or_idx = item.getOi_or_idx();
                    String pd_idx = item.getOi_pd_idx();
                    ProductsVO product = ProductsDAO.getItem(pd_idx);

                    if (product != null && product.getPd_brand_name().equals(bname)) {
                        orderGroup.computeIfAbsent(or_idx, k -> new ArrayList<>()).add(item);
                        if (!orderMap.containsKey(or_idx)) {
                            OrdersVO order = OrdersDAO.getOrders(or_idx);
                            if (order != null) {
                                orderMap.put(or_idx, order);
                            }
                        }
                        if (!productMap.containsKey(pd_idx)) {
                            productMap.put(pd_idx, product);
                        }
                    }
                }


            // 6. request에 Paging 객체와 데이터 저장
            request.setAttribute("paging", paging);
            request.setAttribute("orderGroup", orderGroup);
            request.setAttribute("orderMap", orderMap);
            request.setAttribute("productMap", productMap);
        }

        request.setAttribute("contentPage", "/seller/order_view.jsp");
        return "/seller/Seller_dashboard.jsp";
    }
}
