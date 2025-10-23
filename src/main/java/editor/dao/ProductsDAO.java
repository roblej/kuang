package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.OrdersItemVO;
import mybatis.vo.ProductsVO;
import mybatis.vo.StockVO;
import org.apache.ibatis.session.SqlSession;

import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ProductsDAO {

    public static ProductsVO[] searchProducts(Map<String, Object> map) {
        SqlSession ss = null;
        ProductsVO[] ar = null;
        try {
            ss = FactoryService.getFactory().openSession();
            List<ProductsVO> list = ss.selectList("products.searchProducts", map);
            if (list != null && !list.isEmpty()) {
                ar = new ProductsVO[list.size()];
                ar = list.toArray(ar);
                // 각 상품에 대한 재고 정보 가져오기
                for (ProductsVO product : list) {
                    List<StockVO> stockList = getStockList(product.getPd_idx());
                    if (stockList != null) {
                        // 색상(st_color)으로 먼저 정렬하고, 그 다음 사이즈(st_label)로 정렬
                        Collections.sort(stockList, new Comparator<StockVO>() {
                            @Override
                            public int compare(StockVO s1, StockVO s2) {
                                int colorCompare = s1.getSt_color().compareTo(s2.getSt_color());
                                if (colorCompare != 0) {
                                    return colorCompare;
                                } else {
                                    return s1.getSt_label().compareTo(s2.getSt_label());
                                }
                            }
                        });
                    }
                    product.setStockList(stockList);
                }
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return ar;
    }

//    public static Map<String, Object> getProductsPrice(String pd_name) {
//        SqlSession ss = FactoryService.getFactory().openSession();
//        Map<String, Object> map = new HashMap<>();
//        map.put("pd_name", pd_name);
//
//
//    }

    public static Map<String, Object> add(String pd_name, String pd_price, String pd_ct_lower, String pd_img_url, String pd_brand_name, String pd_text) {
        SqlSession ss = null;
        Map<String, Object> map = new HashMap<>();
        map.put("pd_name", pd_name);
        map.put("pd_price", pd_price);
        map.put("pd_ct_lower", pd_ct_lower);
        map.put("pd_img_url", pd_img_url);
        map.put("pd_brand_name", pd_brand_name);
        map.put("pd_text", pd_text);

        try {
            ss = FactoryService.getFactory().openSession();
            int cnt = ss.insert("products.add", map);
            if (cnt > 0) {
                ss.commit();
            } else {
                ss.rollback();
                map.put("pd_idx", null); // 실패 시 pd_idx를 null로 설정
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return map; // pd_idx가 포함된 map 반환
    }

    public static int addStock(List<StockVO> stockList) {
        SqlSession ss = null;
        int cnt = 0;
        try {
            ss = FactoryService.getFactory().openSession();
            cnt = ss.insert("stock.add", stockList);
            if (cnt > 0) {
                ss.commit();
            } else {
                ss.rollback();
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return cnt;
    }

    public static List<StockVO> getStockList(String pd_idx) {
        SqlSession ss = null;
        List<StockVO> list = null;
        try {
            ss = FactoryService.getFactory().openSession();
            list = ss.selectList("stock.get", pd_idx);
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return list;
    }

    public static int deleteStock(String pd_idx) {
        SqlSession ss = null;
        int cnt = 0;
        try {
            ss = FactoryService.getFactory().openSession();
            cnt = ss.delete("stock.delete", pd_idx);
            if (cnt > 0) {
                ss.commit();
            } else {
                ss.rollback();
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return cnt;
    }

    public static ProductsVO getItem(String pd_idx) {
        SqlSession ss = null;
        ProductsVO vo = null;
        try {
            ss = FactoryService.getFactory().openSession();
            vo = ss.selectOne("products.getItem", pd_idx);
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return vo;
    }

    //하위 카테고리로 분류된 상품 가져오기
    public static ProductsVO[] getCtList(Map<String, String> map) {
        SqlSession ss = null;
        ProductsVO[] Pd_ar = null;
        try {
            ss = FactoryService.getFactory().openSession();
            List<ProductsVO> list = ss.selectList("products.ct_list", map);
            if (list != null && !list.isEmpty()) {
                Pd_ar = new ProductsVO[list.size()];
                Pd_ar = list.toArray(Pd_ar);
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return Pd_ar;
    }
    public static ProductsVO[] getCtList_upper(Map<String, String> map) {
        SqlSession ss = null;
        ProductsVO[] Pd_ar = null;
        try {
            ss = FactoryService.getFactory().openSession();
            List<ProductsVO> list = ss.selectList("products.ct_list_upper", map);
            if (list != null && !list.isEmpty()) {
                Pd_ar = new ProductsVO[list.size()];
                Pd_ar = list.toArray(Pd_ar);
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return Pd_ar;
    }

    public static int update(String idx, String bname, String name,
                             String price, String content, String category, String fname) {
        SqlSession ss = null;
        int cnt = 0;
        try {
            ss = FactoryService.getFactory().openSession();
            Map<String, Object> map = new HashMap<>();
            map.put("pd_idx", idx);
            map.put("pd_name", name);
            map.put("pd_price", price);
            map.put("pd_ct_lower", category);
            map.put("pd_text", content);
            map.put("pd_brand_name", bname);
            map.put("pd_img_url", fname);
            cnt = ss.update("products.update", map);
            if (cnt > 0) {
                ss.commit();
            } else {
                ss.rollback();
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return cnt;
    }

    //하위 카테고리안의 브랜드 가져오기
    public static ProductsVO[] getBrand(String pd_ct_lower) {
        ProductsVO[] b_ar = null;
        SqlSession ss = FactoryService.getFactory().openSession();
        List<ProductsVO> list = ss.selectList("products.brand", pd_ct_lower);
        if (list != null && !list.isEmpty()) {
            b_ar = new ProductsVO[list.size()];
            b_ar = list.toArray(b_ar);
        }
        ss.close();
        return b_ar;
    }

    public static ProductsVO[] getBrand_upper(String pd_ct_upper) {
        ProductsVO[] b_ar = null;
        SqlSession ss = FactoryService.getFactory().openSession();
        List<ProductsVO> list = ss.selectList("products.brand_upper", pd_ct_upper);
        if (list != null && !list.isEmpty()) {
            b_ar = new ProductsVO[list.size()];
            b_ar = list.toArray(b_ar);
        }
        ss.close();
        return b_ar;
    }

    //하위 카테고리와 브랜드로 분류된 상품 가져오기
    public static ProductsVO[] getBrProducts(Map<String, String> map) {
        ProductsVO[] bp_ar = null;
        SqlSession ss = FactoryService.getFactory().openSession();
        List<ProductsVO> list = ss.selectList("products.b_get", map);
        if (list != null && !list.isEmpty()) {
            bp_ar = new ProductsVO[list.size()];
            bp_ar = list.toArray(bp_ar);
        }
        ss.close();
        return bp_ar;
    }
    public static ProductsVO[] getBrProducts_upper(Map<String, String> map) {
        ProductsVO[] bp_ar = null;
        SqlSession ss = FactoryService.getFactory().openSession();
        List<ProductsVO> list = ss.selectList("products.b_get_upper", map);
        if (list != null && !list.isEmpty()) {
            bp_ar = new ProductsVO[list.size()];
            bp_ar = list.toArray(bp_ar);
        }
        ss.close();
        return bp_ar;
    }


    public static OrdersItemVO[] getOrderProducts(String b_name) {
        //myProduct = select oi_or_idx from orders_item
        //where oi_pd_idx = (select pd_idx from products where pd_brand_name = #{admin의 brandname}) 주문상품에 있는 내 아이템들의 사이즈 수량 색상 정보
        OrdersItemVO[] oi_ar = null;
        SqlSession ss = FactoryService.getFactory().openSession();
        List<OrdersItemVO> list = ss.selectList("products.getOrderProducts", b_name);
        if (list != null && !list.isEmpty()) {
            oi_ar = new OrdersItemVO[list.size()];
            oi_ar = list.toArray(oi_ar);
        }
        return oi_ar;
    }

    public static ProductsVO[] getOrders(String or_idx) {
        //select * from orders where or_idx = myProduct 그 상품들이 담긴 주문서 ->주문상태,주문요청사항,배송여부,결제여부,주문날짜,결제방식 확인
        ProductsVO[] o_ar = null;


        return o_ar;
    }

    public static int brandtotalCount(Map<String, String> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.selectOne("products.brandtotalCount", map);
        ss.close();
        return cnt;
    }
    public static int brandtotalCount_upper(Map<String, String> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.selectOne("products.brandtotalCount_upper", map);
        ss.close();
        return cnt;
    }

    public static int getCTCount(String pd_ct_lower) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.selectOne("products.totalCount", pd_ct_lower);
        ss.close();
        return cnt;
    }
    public static int getCTCount_upper(String pd_ct_upper) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.selectOne("products.totalCount_upper", pd_ct_upper);
        ss.close();
        return cnt;
    }

    public static int TotalPrice() {
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.selectOne("products.totalP");
        ss.close();
        return cnt;
    }

    // 사용자 요청: getSearchTotalCount 메소드 (구현 내용은 확인 필요)
    public static int getSearchTotalCount(Map<String, Object> map) {
        SqlSession ss = null;
        int cnt = 0;
        try {
            ss = FactoryService.getFactory().openSession();
            // TODO: products.searchTotalCount 매퍼를 호출하도록 구현 필요
             cnt = ss.selectOne("products.searchTotalCount", map);
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return cnt;
    }


    public static ProductsVO[] getAllpd() {
        ProductsVO[] ar = null;
        SqlSession ss = FactoryService.getFactory().openSession();
        List<ProductsVO> list = ss.selectList("products.getAllpd");
        if (list != null && !list.isEmpty()) {
            ar = new ProductsVO[list.size()];
            ar = list.toArray(ar);
        }
        return ar;
    }
    public static ProductsVO[] getUPperPd(String  ct_upper) {
        ProductsVO[] ar = null;
        SqlSession ss = FactoryService.getFactory().openSession();
        List<ProductsVO> list = ss.selectList("products.getUpperPd", ct_upper);
        if (list != null && !list.isEmpty()) {
            ar = new ProductsVO[list.size()];
            ar = list.toArray(ar);
        }
        return ar;
    }


    public static ProductsVO[] getBestSellerProducts() {
        SqlSession ss = null;
        ProductsVO[] ar = null;
        try {
            ss = FactoryService.getFactory().openSession();
            List<ProductsVO> list = ss.selectList("products.getBestSellerProducts");
            if (list != null && !list.isEmpty()) {
                ar = new ProductsVO[list.size()];
                ar = list.toArray(ar);
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return ar;
    }

    // 사이즈 문자열
    public static List<String> findDistinctSizes(String pd_idx) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            return ss.selectList("stock.findDistinctSizes", pd_idx);
        }
    }

    // 해당 상품의 사이즈에 따른 색상 조회 메서드
    public static int findProductColor(String pd_idx) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            return ss.selectOne("stock.findProductColor", pd_idx);
        }
    }

    public static List<String> findColorsBySize(String pd_idx, String size) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            Map<String, Object> p = new HashMap<>();
            p.put("pd_idx", pd_idx);
            p.put("st_label", size);
            return ss.selectList("stock.findColorsBySize", p);
        }
    }

    //    상품의 색상과 사이즈로 재고 조회하는 메서드
    public static int getProductsStock(String pdIdx, String size, String color) {
        try (org.apache.ibatis.session.SqlSession ss = mybatis.service.FactoryService.getFactory().openSession()) {
            java.util.Map<String, Object> p = new java.util.HashMap<>();
            p.put("pd_idx", pdIdx);
            p.put("st_label", size);
            p.put("st_color", color);
            Integer v = ss.selectOne("stock.productsStock", p);
            return v == null ? 0 : v;
        }
    }


    public static ProductsVO[] searchProductsByName(String name) {
        ProductsVO[] ar = null;
        SqlSession ss = null;
        try {
            ss = FactoryService.getFactory().openSession();
            List<ProductsVO> list = ss.selectList("products.searchProductsByName", name);
            if (list != null && !list.isEmpty()) {
                // 중복 제거 및 stockList 채우기를 위한 Map
                Map<String, ProductsVO> productMap = new HashMap<>();
                for (ProductsVO p : list) {
                    if (!productMap.containsKey(p.getPd_idx())) {
                        productMap.put(p.getPd_idx(), p);
                    }
                }

                // Map의 value들로 최종 목록 생성
                ar = new ProductsVO[productMap.size()];
                productMap.values().toArray(ar);

                // 각 상품에 대한 재고 정보 가져오기
                for (ProductsVO product : ar) {
                    List<StockVO> stockList = getStockList(product.getPd_idx());
                    if (stockList != null) {
                        // 색상(st_color)으로 먼저 정렬하고, 그 다음 사이즈(st_label)로 정렬
                        Collections.sort(stockList, new Comparator<StockVO>() {
                            @Override
                            public int compare(StockVO s1, StockVO s2) {
                                int colorCompare = s1.getSt_color().compareTo(s2.getSt_color());
                                if (colorCompare != 0) {
                                    return colorCompare;
                                } else {
                                    return s1.getSt_label().compareTo(s2.getSt_label());
                                }
                            }
                        });
                    }
                    product.setStockList(stockList);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return ar;
    }

    public static int deleteProduct(String pdIdx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt =  ss.delete("products.deleteProduct", pdIdx);
        if(cnt > 0) {
            ss.commit();
        }else{
            ss.rollback();
        }
        return cnt;
    }
}