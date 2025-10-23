package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.MyPageDAO;
import mybatis.vo.AddrVO;
import mybatis.vo.MyCouponVO;
import mybatis.vo.OrderSummaryVO;
import mybatis.vo.PurchaseListVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class MyOrdersAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String or_idx = request.getParameter("or_idx");
        //해당 주문서의 주문 상품들
        List<PurchaseListVO> items = MyPageDAO.orders_detail(or_idx);
        // 주문상태 → 문자열로 변환
        for (PurchaseListVO vo : items) {
            String status = vo.getOi_deli_status(); // "0","1","2"
            String status2 = vo.getOr_status(); // 주문 상태
            String status3 = vo.getOr_pay_status(); //결제 상태
            String method = vo.getOr_pay_method(); // 결제 방법
            if (status != null) {
                switch (status) {
                    case "0":
                        vo.setOi_deli_status("출고 전");
                        break;
                    case "1":
                        vo.setOi_deli_status("배송 중");
                        break;
                    case "2":
                        vo.setOi_deli_status("배송 완료");
                        break;
                    default:
                        vo.setOi_deli_status("알 수 없음");
                }
            }
            if (status2 != null) {
                switch (status2) {
                    case "0":
                        vo.setOr_status("주문 진행 중");
                        break;
                    case "1":
                        vo.setOr_status("구매 확정");
                        break;
                    case "2":
                        vo.setOr_status("주문 취소");
                        break;
                    default:
                        vo.setOr_status("알 수 없음");
                }
            }
            if(status3 != null){
                switch (status3){
                    case "0":
                        vo.setOr_pay_status("결제 전");
                        break;
                    case "1":
                        vo.setOr_pay_status("결제 완료");
                        break;
                }
            }
            if(method != null){
                switch (method){
                    case "0":
                        vo.setOr_pay_method("무통장입금");
                        break;
                    case "1":
                        vo.setOr_pay_method("신용카드");
                        break;
                    case "2":
                        vo.setOr_pay_method("카카오페이");
                        break;
                    default:
                        vo.setOr_pay_method("알 수 없음");
                }
            }
        }
        //배송지
        String ar_idx = items.get(0).getOr_ar_idx();
        AddrVO addr = MyPageDAO.get_addr(ar_idx);
        request.setAttribute("items", items);
        request.setAttribute("addr", addr);

        //결제 정보
        String cp_idx = items.get(0).getOr_cp_idx(); //cp_idx
        MyCouponVO vo = MyPageDAO.coupon_info(cp_idx);
        String p_type = vo.getP_type(); //0이면 % 단위, 1이면 원 단위
        String discount = vo.getP_discount_value(); //할인율 or 할인 금액

        int productAmount = Integer.parseInt(items.get(0).getOr_total_price());

        // 배송비 (50,000 이상 무료)
        int deliveryFee = productAmount >= 50000 ? 0 : 3000;

        // 쿠폰 할인 (예시: DB에서 가져와야 정확하지만 일단 0원 처리)
        int couponDiscount = 0;
        if (cp_idx != null && !"0".equals(cp_idx)) { // 쿠폰이 적용된 경우만
            if ("0".equals(p_type)) {
                // % 할인
                int rate = Integer.parseInt(discount); // 예: 10 (%)
                couponDiscount = (int)(productAmount * (rate / 100.0));
            } else if ("1".equals(p_type)) {
                // 원 단위 할인
                couponDiscount = Integer.parseInt(discount);
            }
        }
        // 포인트 사용 (임시로 0원)
        int pointDiscount = 0;

        // 최종 금액
        int finalAmount = productAmount + deliveryFee - couponDiscount - pointDiscount;

        // Summary VO 생성
        OrderSummaryVO summary = new OrderSummaryVO();
        summary.setProductAmount(productAmount);
        summary.setDeliveryFee(deliveryFee);
        summary.setCouponDiscount(couponDiscount);
        summary.setPointDiscount(pointDiscount);
        summary.setFinalAmount(finalAmount);

        // JSP에 전달
        request.setAttribute("summary", summary);


        return "MyPage/MyOrdersDetail.jsp";
    }
}
