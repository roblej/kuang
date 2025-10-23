package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.AddrVO;
import mybatis.vo.MyCartVO;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.ServletOutputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class CartDAO {
    // 로그인한 사용자의 장바구니 정보를 가져오는 코드

    public void deleteCart(String cr_idx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            int result = ss.delete("cart.deleteCartItem", cr_idx);
            if(result > 0) {
                // 삭제 성공시 커밋
                ss.commit();
            } else {
                System.out.println("❗ 삭제 실패: 삭제된 row 수 0 → cr_idx 존재 안함");
                ss.rollback();
            }
        } catch (Exception e) {
            ss.rollback();
            e.printStackTrace(); // 로그 출력 (또는 Logger 사용)
        } finally {
            ss.close();
            System.out.println();
        }
    }

// CartDAO.java
// getCartWithProduct 메서드
    public static List<MyCartVO> getCartWithProduct(String mb_idx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            return ss.selectList("cart.getCartWithProduct", mb_idx);
        } finally {
            ss.close();
        }
    }

    public static void updateQuantity(int mb_idx, String productId, String quantity) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            Map<String, Object> param = new java.util.HashMap<>();
            param.put("mb_idx", mb_idx);
            param.put("productId", productId);
            param.put("quantity", quantity);
            ss.update("cart.updateQuantity", param);
            ss.commit();
        } finally {
            ss.close();
        }
    }

    public static Map<String, Object> getCartSummary(int mb_idx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            return ss.selectOne("cart.getCartSummary", mb_idx);
        } finally {
            ss.close();
        }
    }

    // CartDAO.java
    public static List<Map<String, Object>> getCartItemsForCheckout(String mb_idx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        List<Map<String, Object>> list = ss.selectList("cart.getCartItemsForCheckout", mb_idx);
        ss.close();
        return list;
    }

    // 장바구니 수량 업데이트
    // CartDAO.java
    // 장바구니 수량 업데이트: 영향 행 수 반환
    // 장바구니 수량 '설정' (존재하면 바꾸고, 없으면 0 반환)
    public int updateQuantity(int mb_idx, String pd_idx, String cr_label, String cr_color, int quantity) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            Map<String, Object> param = new HashMap<>();
            param.put("cr_mb_idx",    mb_idx);
            param.put("cr_pd_idx",    pd_idx);
            param.put("cr_label",     cr_label);
            param.put("cr_color",     cr_color);   // 색상 쓰지 않으면 제거
            param.put("cr_quantity",  quantity);

            int rows = ss.update("cart.updateQuantity", param);
            if (rows > 0) ss.commit(); else ss.rollback();
            return rows; // ★ 영향행 수 반환
        } finally {
            ss.close();
        }
    }

    // 장바구니 아이템 삭제(한개의 상품)
    public void deleteCartItem(int mb_idx, String pd_idx, String cr_label, String cr_color) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            Map<String, Object> param = new HashMap<>();
            param.put("cr_mb_idx", mb_idx);
            param.put("cr_pd_idx", pd_idx);
            param.put("cr_label", cr_label);
            param.put("cr_color", cr_color);
            ss.delete("cart.deleteCartItem2", param);
            ss.commit();
        } finally {
            ss.close();
        }
    }

    // 장바구니 아이템 추가
    // CartDAO.java
    public void addCartItem(int mb_idx, String pd_idx, String cr_label, int quantity, String cr_color) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            Map<String, Object> param = new HashMap<>();
            param.put("cr_mb_idx", mb_idx);
            param.put("cr_pd_idx", pd_idx);
            param.put("cr_label", cr_label);
            param.put("cr_quantity", quantity);
            param.put("cr_color", cr_color);
            ss.insert("cart.addCartItem", param);
            ss.commit();
        } finally {
            ss.close();
        }
    }

    /**
     * 회원의 장바구니에 있는 모든 아이템을 삭제합니다.
     * @param mb_idx 회원 고유 번호
     */
    public void deleteAllCartItems(int mb_idx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            ss.delete("cart.deleteAllCartItems", mb_idx);
            ss.commit();
        } finally {
            ss.close();
        }
    }

    public static MyCartVO[] findMycart(String mb_idx){
        SqlSession ss=  FactoryService.getFactory().openSession();
        MyCartVO[] cart = null;
        List<MyCartVO> list = null;
        try{
            list = ss.selectList("cart.getCartWithProduct", mb_idx);
            cart = new MyCartVO[list.size()];
            cart = list.toArray(cart);
        }  finally {
            ss.close();
        }
        return cart;
    }

    // cart-idx로 업데이트하는 메서드
    public void updateQuantityByCartIdx(int mbIdx, int crIdx, int quantity) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            Map<String, Object> p = new HashMap<>();
            p.put("cr_mb_idx", mbIdx);
            p.put("cr_idx", crIdx);
            p.put("cr_quantity", quantity);
            ss.update("cart.updateQuantityByCartIdx", p);
            ss.commit();
        } finally {
            ss.close();
        }
    }

    // 행 pk로 삭제
    public void deleteCartItemByCartIdx(int mb_idx, int cr_idx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            Map<String,Object> p = new HashMap<>();
            p.put("cr_mb_idx", mb_idx);
            p.put("cr_idx", cr_idx);
            ss.delete("cart.deleteCartItemByCartIdx", p);
            ss.commit();
        } finally { ss.close(); }
    }
}

