package editor.action.category;

import editor.action.Action;
import editor.dao.ProductsDAO;
import editor.util.Paging;
import mybatis.vo.ProductsVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.HashMap;
import java.util.Map;

public class Ct_productsAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
// "ct_upper" 파라미터를 받아옵니다.
        String pd_ct_upper_raw = request.getParameter("ct_upper");

// 파라미터 값이 null이 아니면 소문자로 바꾸고, null이면 빈 문자열("")을 할당합니다.
        String pd_ct_upper = (pd_ct_upper_raw != null) ? pd_ct_upper_raw.toLowerCase() : "";

// "ct_lower" 파라미터에 대해서도 동일하게 처리합니다.
        String pd_ct_lower_raw = request.getParameter("ct_lower");
        String pd_ct_lower = (pd_ct_lower_raw != null) ? pd_ct_lower_raw.toLowerCase() : "";
        String cPage = request.getParameter("cPage");

        Paging p = new Paging(15, 10); // 12 products per page, 5 pages per block
        int total = 0;
        if(pd_ct_lower == null || pd_ct_lower.length() == 0){
            total = ProductsDAO.getCTCount_upper(pd_ct_upper);
        }else {
            // 1. 총 게시물 수 구하기
            total = ProductsDAO.getCTCount(pd_ct_lower);
        }
            p.setTotalCount(total);

            // 2. 현재 페이지 값 정하기
            if (cPage == null || cPage.trim().length() == 0) {
                p.setNowPage(1);
            } else {
                p.setNowPage(Integer.parseInt(cPage));
            }
            Map<String, String> map = new HashMap<>();
            map.put("begin", String.valueOf(p.getBegin()));
            map.put("end", String.valueOf(p.getEnd()));
        ProductsVO[] ar = null;
        if(pd_ct_lower == null || pd_ct_lower.length() == 0) {
            map.put("pd_ct_upper", pd_ct_upper);
            ar = ProductsDAO.getCtList_upper(map);
        }else {
            map.put("pd_ct_lower", pd_ct_lower);
            ar = ProductsDAO.getCtList(map);
        }
            request.setAttribute("Pd_ar", ar);
            request.setAttribute("paging", p);
            ProductsVO[] b_ar = null;
        if(pd_ct_lower == null || pd_ct_lower.length() == 0) {
            b_ar = ProductsDAO.getBrand_upper(pd_ct_upper);
            System.out.println(pd_ct_upper);
        }else {
            b_ar = ProductsDAO.getBrand(pd_ct_lower);
        }
            request.setAttribute("b_ar", b_ar);
        return "template/ct_products.jsp";
    }
}