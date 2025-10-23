package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.OrdersItemVO;
import mybatis.vo.StockVO;
import org.apache.ibatis.session.SqlSession;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class OrdersItemDAO {
    public static OrdersItemVO[] getOrderProducts(String bname,int start,int pageSize,String searchType){
        //myProduct = select oi_or_idx from orders_item
        //where oi_pd_idx = (select pd_idx from products where pd_brand_name = #{admin의 brandname}) 주문상품에 있는 내 아이템들의 사이즈 수량 색상 정보
        OrdersItemVO[] oi_ar = null;
        Map<String,Object> map = new HashMap<>();
        map.put("bname",bname);
        map.put("start",start);
        map.put("pageSize",pageSize);
        map.put("searchType",searchType);
        SqlSession ss = FactoryService.getFactory().openSession();
        List<OrdersItemVO> list = ss.selectList("ordersItem.getOrderProducts", map);
        if(list != null && !list.isEmpty()){
            oi_ar =  new OrdersItemVO[list.size()];
            oi_ar= list.toArray(oi_ar);
        }
        return oi_ar;
    }
    public static int getTotalCount(String bname,String searchType){
        int cnt = 0;
        Map<String,Object> map = new HashMap<>();
        map.put("bname",bname);
        map.put("searchType",searchType);
        SqlSession ss = FactoryService.getFactory().openSession();
        cnt = ss.selectOne("ordersItem.getTotalCount", map);
        return cnt;
    }

    // 새로운 메서드: 페이징된 고유한 주문 ID 목록 가져오기
    public static List<String> getPaginatedOrderIds(Map<String, Object> map) {
        SqlSession ss = null;
        List<String> orderIds = new ArrayList<>();
        try {
            ss = FactoryService.getFactory().openSession();
            orderIds = ss.selectList("ordersItem.getPaginatedOrderIds", map);
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return orderIds;
    }

    // 새로운 메서드: 고유한 주문 ID의 총 개수 가져오기
    public static int getTotalDistinctOrderCount(Map<String, Object> map) {
        int cnt = 0;
        SqlSession ss = null;
        try {
            ss = FactoryService.getFactory().openSession();
            cnt = ss.selectOne("ordersItem.getTotalDistinctOrderCount", map);
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return cnt;
    }

    // 새로운 메서드: 주어진 주문 ID 목록에 해당하는 모든 OrdersItemVO 가져오기
    public static OrdersItemVO[] getOrdersItemsByOrderIds(List<String> orderIds) {
        OrdersItemVO[] oi_ar = null;
        SqlSession ss = null;
        try {
            ss = FactoryService.getFactory().openSession();
            List<OrdersItemVO> list = ss.selectList("ordersItem.getOrdersItemsByOrderIds", orderIds);
            if (list != null && !list.isEmpty()) {
                oi_ar = new OrdersItemVO[list.size()];
                list.toArray(oi_ar);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return oi_ar;
    }

    public static int updateDeliveryStatus(String orIdx, String oiDeliNum,String bname, String oiDeliStatus) {
        int cnt = 0;
        SqlSession ss = null;
        Map<String,Object> map = new HashMap<>();
        map.put("oi_or_idx", orIdx);
        map.put("oi_deli_num", oiDeliNum);
        map.put("oi_deli_status",oiDeliStatus);
        map.put("pd_brand_name",bname);
        try {
            ss = FactoryService.getFactory().openSession();
            cnt = ss.update("ordersItem.updateDeliveryStatus", map);
            System.out.println(cnt);
            if (cnt > 0) {
                ss.commit();
            } else {
                ss.rollback();
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
            ss.close();
            }
        }

        return cnt;
    }
    public static int updateStatus(String orIdx, String oiStatus,String bname) {
        int cnt = 0;
        SqlSession ss = null;
        Map<String,Object> map = new HashMap<>();
        map.put("oi_or_idx", orIdx);
        map.put("oi_status", oiStatus);
        map.put("pd_brand_name",bname);
        try {
            ss = FactoryService.getFactory().openSession();
            cnt = ss.update("ordersItem.updateStatus", map);
            System.out.println(cnt);
            if (cnt > 0) {
                ss.commit();
            } else {
                ss.rollback();
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return cnt;

    }

    public static Long getTotalSales(Map<String, Object> map) {
        SqlSession ss = null;
        Long totalSales = 0L;
        try {
            ss = FactoryService.getFactory().openSession();
            totalSales = ss.selectOne("ordersItem.getTotalSales", map);
            if (totalSales == null) {
                totalSales = 0L;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return totalSales;
    }

    public static int getDeliStatus(String bname,int deliStatus) {
        SqlSession ss = null;
        Map<String,Object> map = new HashMap<>();
        map.put("bname", bname);
        map.put("status", deliStatus);
        int status = 0;
        try {
            ss = FactoryService.getFactory().openSession();

            status = ss.selectOne("ordersItem.getDeliStatus", map);

        }catch (Exception e) {
            e.printStackTrace();
        }finally {
            if (ss != null) {
                ss.close();
            }
        }
        return status;
    }
    // 배송완료만 카운트 된 상품을 카운트해서 판매량을 알려주는 메서드
    public static int getSoldCount(String pd_idx) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            return ss.selectOne("ordersItem.soldCount", pd_idx);
        }

    }


    // 상품 누적 판매량 조회 메서드
    public static String sumSoldQtyByProduct(String pd_idx) {
        try(SqlSession ss = FactoryService.getFactory().openSession()) {
            return ss.selectOne("stock.sumSoldQtyByProduct", pd_idx);
        }
    }



    public static String getPdIdxByOiIdx(String oiIdx) {
        SqlSession ss = null;
        String pdIdx = null;
        try {
            ss = FactoryService.getFactory().openSession();
            pdIdx = ss.selectOne("ordersItem.getPdIdxByOiIdx", oiIdx);
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return pdIdx;
    }

    public static List<OrdersItemVO> selectOrderedItemsWithDetails(String or_mb_idx) {
        SqlSession ss = null;
        List<OrdersItemVO> list = null;
        try {
            ss = FactoryService.getFactory().openSession();
            // XML의 select id를 호출하고 파라미터를 전달합니다.
            list = ss.selectList("ordersItem.selectOrderedItemsWithDetails", or_mb_idx);
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return list;
    }

}