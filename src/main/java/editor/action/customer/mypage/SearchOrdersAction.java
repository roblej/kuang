package editor.action.customer.mypage;

import editor.action.Action;
import editor.dao.MyPageDAO;
import mybatis.vo.PurchaseListVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class SearchOrdersAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        HttpSession session = request.getSession();
        if (session == null || session.getAttribute("mb_idx") == null) {
            return "/login.jsp"; //로그인이 안된 상태일 때
        }
        Object mb_idx = session.getAttribute("mb_idx");
        String months = request.getParameter("months"); // 프론트에서 버튼 누를 때 같이 전달
        if (months == null) months = "1"; // 기본 1개월

        Map<String,Object> map = new HashMap<>();
        map.put("mb_idx", mb_idx);
        map.put("months", Integer.parseInt(months));

        List<PurchaseListVO> list = MyPageDAO.purchase_list_period(map);
        System.out.println(list);
        // 주문상태 → 문자열로 변환
        for (PurchaseListVO vo : list) {
            String status = vo.getOi_deli_status(); // 배송 상태 / "0","1","2"
            String status2 = vo.getOr_status(); // 주문 상태
            String status3 = vo.getOr_pay_status(); //결제 상태 0: 결제 전 1: 결제 완료
            if (status != null) {
                switch (status) {
                    case "0":
                        vo.setOi_deli_status("배송 전");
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
                        vo.setOr_status("주문 완료");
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
        }
        request.setAttribute("list", list);

        return "/MyPage/purchaseList.jsp";
    }
}
