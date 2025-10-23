package mybatis.dto;

import java.util.List;

public class OrderResultVO {
    private String orderId;        // 생성된 주문 PK
    private int totalPrice;        // 총 결제 금액
    private String orderName;      // '첫상품 외 N건'
    private BuyerDTO buyer;        // 구매자 정보
    private List<OrderItemSummaryDTO> items; // 주문 상품 요약
    private boolean success;       // 성공/실패
    private String message;        // 실패 메시지 등
    // getters/setters

    public String getOrderId() {
        return orderId;
    }

    public void setOrderId(String orderId) {
        this.orderId = orderId;
    }

    public int getTotalPrice() {
        return totalPrice;
    }

    public void setTotalPrice(int totalPrice) {
        this.totalPrice = totalPrice;
    }

    public String getOrderName() {
        return orderName;
    }

    public void setOrderName(String orderName) {
        this.orderName = orderName;
    }

    public BuyerDTO getBuyer() {
        return buyer;
    }

    public void setBuyer(BuyerDTO buyer) {
        this.buyer = buyer;
    }

    public List<OrderItemSummaryDTO> getItems() {
        return items;
    }

    public void setItems(List<OrderItemSummaryDTO> items) {
        this.items = items;
    }

    public boolean isSuccess() {
        return success;
    }

    public void setSuccess(boolean success) {
        this.success = success;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }
}
