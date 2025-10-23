package editor.action.seller;

import editor.action.Action;
import editor.dao.AddrDAO;
import editor.dao.MembersDAO;
import editor.dao.OrdersDAO;
import editor.dao.ProductsDAO;
import mybatis.vo.*;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class OrderDetailAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String or_idx = request.getParameter("or_idx");
        HttpSession session = request.getSession();
        //세션에서 로그인한 판매자의 정보가져옴(브랜드써야함)
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        if (admin == null) {
            return "/admin/Admin_Login.jsp";
        }
        // 1. 주문 기본 정보 가져오기
        OrdersVO order = OrdersDAO.getOrders(or_idx);

        // 2. 주문에 포함된 상품 목록 가져오기
        OrdersItemVO[] orderItems = OrdersDAO.getOrderItems(or_idx,admin.getAd_brand_name());

        // 3. 상품 정보를 담을 Map 생성
        Map<String, ProductsVO> productMap = new HashMap<>();
        if (orderItems != null) {
            for (OrdersItemVO item : orderItems) {
                String pd_idx = item.getOi_pd_idx();
                //pd_idx가 맵에 키로 존재하지않으면,해당키와 키를가진 Products정보를 맵에 담음
                if (!productMap.containsKey(pd_idx)) {
                    productMap.put(pd_idx, ProductsDAO.getItem(pd_idx));
                }
            }
        }

        // 4. 구매자 정보 및 배송지 정보 가져오기
        MembersVO[] members = null;
        MembersVO member = null;
        if (order != null) {
            //주문에 들어가있는 구매자 idx로 주문자의 정보 가져옴
            List<MembersVO> list = MembersDAO.searchMembers("mb_idx", order.getOr_mb_idx());
            members = new MembersVO[list.size()];
            list.toArray(members);
            //DAO 재활용이라 list로 받는데, idx로 쿼리해서 결과 하나라서 0번지를 할당
            member = members[0];
        }
        String ar_idx = order.getOr_ar_idx();
        //주문서에 들어있는 주소정보 가져옴
        AddrVO ar = AddrDAO.getAddr(ar_idx);

        // 5. Request에 데이터 저장
        request.setAttribute("order", order);
        request.setAttribute("orderItems", orderItems);
        request.setAttribute("productMap", productMap);
        request.setAttribute("member", member);
        request.setAttribute("bname",admin.getAd_brand_name());
        request.setAttribute("ar", ar);
        // 6. 상세 페이지로 이동
        request.setAttribute("contentPage", "/seller/order_detail.jsp");
        return "/seller/Seller_dashboard.jsp";
    }
}
