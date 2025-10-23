package editor.action.category;

import editor.action.Action;
import editor.dao.ProductsDAO;
import editor.util.Paging;
import mybatis.vo.ProductsVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.HashMap;
import java.util.Map;

public class Ct_upperpdAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        String ct_upper = request.getParameter("ct_upper");
        String pd_brand_name = request.getParameter("pd_brand_name");
        String cPage = request.getParameter("cPage");
        Paging p = new Paging(12, 3);
        // 1. 총 게시물 수 구하기
        Map<String, String> count_map = new HashMap<>();
        count_map.put("ct_upper", ct_upper);
        count_map.put("pd_brand_name", pd_brand_name);
        int total = ProductsDAO.brandtotalCount_upper(count_map);
        p.setTotalCount(total);

        // 2. 현재 페이지 값 정하기
        if(cPage == null || cPage.trim().length() == 0){
            p.setNowPage(1);
        }else{
            p.setNowPage(Integer.parseInt(cPage));
        }

        Map<String, String> map = new HashMap<>();
        map.put("ct_upper", ct_upper);
        map.put("pd_brand_name", pd_brand_name);
        map.put("begin", String.valueOf(p.getBegin()));
        map.put("end", String.valueOf(p.getEnd()));
        ProductsVO[] bp_ar = ProductsDAO.getBrProducts_upper(map);
        System.out.println("bp_ar = " + bp_ar.length);
        if (bp_ar == null) {
            bp_ar = new ProductsVO[0];
        }

        request.setAttribute("products", bp_ar);
        request.setAttribute("paging", p);

        return "template/ct_lowerpd.jsp";
    }
}