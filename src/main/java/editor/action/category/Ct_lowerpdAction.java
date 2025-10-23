package editor.action.category;

import editor.action.Action;
import editor.dao.ProductsDAO;
import editor.util.Paging;
import mybatis.vo.ProductsVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.HashMap;
import java.util.Map;

public class Ct_lowerpdAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        String pd_ct_lower = request.getParameter("pd_ct_lower");
        String pd_brand_name = request.getParameter("pd_brand_name");
        String cPage = request.getParameter("cPage");

        Paging p = new Paging(12, 3);

        // 1. 총 게시물 수 구하기
        Map<String, String> count_map = new HashMap<>();
        count_map.put("pd_ct_lower", pd_ct_lower);
        count_map.put("pd_brand_name", pd_brand_name);
        int total = ProductsDAO.brandtotalCount(count_map);
        p.setTotalCount(total);

        // 2. 현재 페이지 값 정하기
        if(cPage == null || cPage.trim().length() == 0){
            p.setNowPage(1);
        }else{
            p.setNowPage(Integer.parseInt(cPage));
        }

        Map<String, String> map = new HashMap<>();
        map.put("pd_ct_lower", pd_ct_lower);
        map.put("pd_brand_name", pd_brand_name);
        map.put("begin", String.valueOf(p.getBegin()));
        map.put("end", String.valueOf(p.getEnd()));

        ProductsVO[] bp_ar = ProductsDAO.getBrProducts(map);
        if (bp_ar == null) {
            bp_ar = new ProductsVO[0];
        }

        request.setAttribute("products", bp_ar);
        request.setAttribute("paging", p);

        return "template/ct_lowerpd.jsp";
    }
}