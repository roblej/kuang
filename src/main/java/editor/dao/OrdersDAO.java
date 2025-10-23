package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.OrdersItemVO;
import mybatis.vo.OrdersVO;
import org.apache.ibatis.session.SqlSession;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class OrdersDAO {

    public static OrdersVO getOrders(String or_idx) {
        SqlSession ss = null;
        OrdersVO vo = null;
        try {
            ss = FactoryService.getFactory().openSession();
            vo = ss.selectOne("orders.getOrders", or_idx);
        }catch (Exception e) {
            e.printStackTrace();
        }finally
        {
            if (ss != null) {
                ss.close();
            }
        }
        return vo;
    }

    public static OrdersItemVO[] getOrderItems(String or_idx,String ad_brand_name) {
        SqlSession ss = null;
        OrdersItemVO[] ar = null;
        Map<String,String> map = new HashMap<>();
        map.put("pd_brand_name",ad_brand_name);
        map.put("or_idx",or_idx);
        try {
            ss = FactoryService.getFactory().openSession();
            List<OrdersItemVO> list = ss.selectList("orders.getOrderItems", map);
            if (list != null && !list.isEmpty()) {
                ar = new OrdersItemVO[list.size()];
                list.toArray(ar);
            }
        }catch (Exception e) {
            e.printStackTrace();
        }finally
        {
            if (ss != null) {
                ss.close();
            }
        }
        return ar;
    }

    public static int StatusUpdate(String or_idx) {
        int cnt = 0;
        SqlSession ss = null;

        return cnt;
    }


    // ============== 결제 관련 DB 메서드 DTO 사용 =====================//
    /** 단일 주문 insert (PK는 useGeneratedKeys 로 OrdersVO.or_idx 에 세팅됨) */
    public int addOrder(OrdersVO order) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.insert("orders.addOrder", order);
            ss.commit();
            return n;
        }
    }

    /** 단일 주문아이템 insert */
    public int addOrderItem(OrdersItemVO item) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            int n = ss.insert("orders.addOrderItem", item);
            ss.commit();
            return n;
        }
    }

    /** 주문 상태/결제상태 업데이트 (결제 완료 시 호출) */
    public int updateOrderStatus(String orIdx, String orStatus, String orPayStatus) {
        try (SqlSession ss = FactoryService.getFactory().openSession()) {
            OrdersVO param = new OrdersVO();
            param.setOr_idx(orIdx);
            // mapper에서 #{orStatus}, #{orPayStatus}, #{orIdx} 를 쓰므로
            // OrdersVO 에 대응 프로퍼티가 없으면 param 대신 Map을 써도 됩니다.
            param.setOr_status(orStatus);
            param.setOr_pay_status(orPayStatus);

            int n = ss.update("orders.updateOrderStatus", param);
            ss.commit();
            return n;
        }
    }
    /**
     * 트랜잭션으로 주문 + 주문아이템 여러 건을 한꺼번에 생성
     * - orders.addOrder 로 PK(or_idx) 생성
     * - 각 OrdersItemVO 에 oi_or_idx 세팅 후 orders.addOrderItem 반복
     * - 모두 성공 시 commit, 실패 시 rollback
     * @return 생성된 or_idx (주문 PK)
     */
    public String createOrderWithItems(OrdersVO order, List<OrdersItemVO> items) {
        SqlSession ss = FactoryService.getFactory().openSession(false); // 수동 커밋
        try {
            // 1) 주문 생성
            ss.insert("orders.addOrder", order); // useGeneratedKeys -> order.or_idx 세팅됨
            String orIdx = order.getOr_idx();

            // 2) 라인아이템 생성
            if (items != null) {
                for (OrdersItemVO it : items) {
                    it.setOi_or_idx(orIdx); // FK 세팅
                    ss.insert("orders.addOrderItem", it);
                }
            }

            ss.commit();
            return orIdx;
        } catch (Exception e) {
            ss.rollback();
            throw e;
        } finally {
            ss.close();
        }
    }
// ================================================//

    public static int getOrderCount(String bname) {
        SqlSession ss = null;
        int cnt = 0;
        try {
            ss = FactoryService.getFactory().openSession();
            cnt = ss.selectOne("orders.getOrderCount", bname);
        }catch (Exception e) {
            e.printStackTrace();
        }finally {
            if(ss != null){
                ss.close();
            }
        }
        return cnt;
    }

    // 결제 완료 후 주문 상태를 업데이트하는 메서드
    public void updateOrderStatus(String orIdx, int orStatus, int orPayStatus) {

        SqlSession ss = FactoryService.getFactory().openSession();

        try {
            // 여러 매개변수를 매퍼에 전달하기 위해 Map 사용
            Map<String, Object> updateParams = new HashMap<>();
            updateParams.put("orIdx", orIdx);
            updateParams.put("orStatus", orStatus);
            updateParams.put("orPayStatus", orPayStatus);

            ss.update("orders.updateOrderStatus", updateParams);
            ss.commit();
        } catch (Exception e) {
            ss.rollback();
            e.printStackTrace();
        } finally {
            // 이전에 getSqlSession()으로 얻어온 SqlSession 객체를 닫아야 합니다.
            if(ss != null) ss.close();
        }
    }

    public Map<String, Object> getOrderByMerchantUid(String merchantUid) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {

            // "OrderMapper.getOrderByMerchantUid" 매퍼를 호출합니다.
            // 매개변수는 String 타입의 merchantUid를 전달합니다.
            return ss.selectOne("orders.getOrderByMerchantUid", merchantUid);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
    }

    // 주문 번호로 주문 상세 정보를 조회하는 메서드
    public Map<String, Object> getOrderDetails(String orderId) {
        SqlSession ss = null;
        try {
            ss = FactoryService.getFactory().openSession();
            return ss.selectOne("orders.getOrderDetails", orderId);
        } finally {
            if(ss != null) ss.close();
        }
    }

    // 주문 상세 정보(OrdersVO)를 가져오는 메서드
    public static OrdersVO getCheckOrders(String orderId) {
        SqlSession ss = null;
        OrdersVO orderDetails = null;

        try {
            ss = FactoryService.getFactory().openSession();
            // orders-mapper.xml의 namespace="orders", id="getOrders_v2" 쿼리를 호출하도록 수정
            orderDetails = ss.selectOne("orders.getOrders_v2", orderId);
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return orderDetails;
    }

    /** (검증용) 결제 직전/직후 주문 단건 조회 */
    public static OrdersVO getOrderForVerify(String orIdx) {
        SqlSession ss = null;
        try {
            ss = FactoryService.getFactory().openSession();
            return ss.selectOne("orders.getOrderForVerify", orIdx);
        } finally {
            if (ss != null) ss.close();
        }
    }

    /**
     * 결제 성공 후: 포인트 차감(사용분) + 적립 + 주문 상태/결제수단 업데이트를
     * 한 트랜잭션으로 처리한다.
     * - members.deductPoint : 보유 포인트가 충분할 때만 1건 업데이트 (동시성 방어)
     * - members.earnPoint   : 적립 포인트
     * - members.insertPointHistory : 이력 기록 (SPEND / EARN)
     * - orders.updateOrderStatus   : 주문/결제 상태 + 결제수단 반영
     *
     * @param orIdx 주문 번호(PK)
     * @param mbIdx 회원 번호
     * @param payMethod 결제수단 (예: "CARD", "KAKAOPAY" 등)
     * @param earnAmount 적립할 포인트 (없으면 0)
     * @return true 성공, false 실패(포인트 부족 등으로 롤백)
     */
    public static boolean finalizePaymentAndPoints(String orIdx, String mbIdx,
                                                   String payMethod, int earnAmount) {
        SqlSession ss = FactoryService.getFactory().openSession(false); // 수동 커밋
        try {
            // 1) 주문 조회 (검증)
            OrdersVO order = ss.selectOne("orders.getOrderForVerify", orIdx);
            if (order == null || !mbIdx.equals(order.getOr_mb_idx())) {
                ss.rollback();
                return false;
            }
            // 이미 결제완료면 중복 처리 방지
            if ("1".equals(order.getOr_pay_status())) {
                ss.rollback();
                return true;
            }

            // 사용 포인트 파싱
            int used = 0;
            try { used = Integer.parseInt(String.valueOf(order.getOr_point_used())); } catch (Exception ignore) {}

            // 2) 포인트 차감 (사용분)
            if (used > 0) {
                Map<String, Object> p = new HashMap<>();
                p.put("mb_idx", mbIdx);
                p.put("amount", used);
                int rows = ss.update("members.deductPoint", p);
                if (rows != 1) { // 포인트 부족/경합 등
                    ss.rollback();
                    return false;
                }
                // 사용 이력
                Map<String, Object> hist = new HashMap<>();
                hist.put("mb_idx", mbIdx);
                hist.put("type", "SPEND");
                hist.put("amount", used);
                hist.put("desc", "주문 사용 포인트 (or_idx=" + orIdx + ")");
                ss.insert("members.insertPointHistory", hist);
            }

            // 3) 포인트 적립
            if (earnAmount > 0) {
                Map<String, Object> p = new HashMap<>();
                p.put("mb_idx", mbIdx);
                p.put("amount", earnAmount);
                ss.update("members.earnPoint", p);

                Map<String, Object> hist = new HashMap<>();
                hist.put("mb_idx", mbIdx);
                hist.put("type", "EARN");
                hist.put("amount", earnAmount);
                hist.put("desc", "주문 적립 포인트 (or_idx=" + orIdx + ")");
                ss.insert("members.insertPointHistory", hist);
            }

            // 4) 주문 상태/결제상태/결제수단 업데이트
            Map<String, Object> up = new HashMap<>();
            up.put("orIdx", orIdx);
            up.put("mb_idx", mbIdx);
            up.put("orStatus", "1");       // 주문확정
            up.put("orPayStatus", "1");    // 결제완료
            up.put("or_pay_method", payMethod);
            ss.update("orders.updateOrderStatus", up);

            ss.commit();
            return true;
        } catch (Exception e) {
            try { ss.rollback(); } catch (Exception ignore) {}
            e.printStackTrace();
            return false;
        } finally {
            if (ss != null) ss.close();
        }
    }


    // 주문에 포함된 상품 목록(OrdersItemVO)을 가져오는 메서드
    public static OrdersItemVO[] getCheckOrderItems(String orderId) {
        SqlSession ss = null;
        List<OrdersItemVO> list = null;

        try {
            ss = FactoryService.getFactory().openSession();
            // orders-mapper.xml의 namespace="orders", id="getOrderItems_v2" 쿼리를 호출하도록 수정
            list = ss.selectList("orders.getOrderItems_v2", orderId);
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        if (list != null && !list.isEmpty()) {
            return list.toArray(new OrdersItemVO[list.size()]);
        }
        return null;
    }

    public static List<mybatis.dto.SalesDataDTO> getSalesByDay(String brandName, String date) {
        SqlSession ss = null;
        List<mybatis.dto.SalesDataDTO> list = null;
        try {
            ss = FactoryService.getFactory().openSession();
            Map<String, String> map = new HashMap<>();
            map.put("brandName", brandName);
            map.put("date", date);
            list = ss.selectList("orders.getSalesByDay", map);
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return list;
    }

    public static List<mybatis.dto.SalesDataDTO> getSalesByMonth(String brandName, String year, String month) {
        SqlSession ss = null;
        List<mybatis.dto.SalesDataDTO> list = null;
        try {
            ss = FactoryService.getFactory().openSession();
            Map<String, String> map = new HashMap<>();
            map.put("brandName", brandName);
            map.put("year", year);
            map.put("month", month);
            list = ss.selectList("orders.getSalesByMonth", map);
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return list;
    }

    public static List<mybatis.dto.SalesDataDTO> getSalesByYear(String brandName, String year) {
        SqlSession ss = null;
        List<mybatis.dto.SalesDataDTO> list = null;
        try {
            ss = FactoryService.getFactory().openSession();
            Map<String, String> map = new HashMap<>();
            map.put("brandName", brandName);
            map.put("year", year);
            list = ss.selectList("orders.getSalesByYear", map);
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
