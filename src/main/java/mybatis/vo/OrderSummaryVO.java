package mybatis.vo;
public class OrderSummaryVO {
    private int productAmount;   // 상품 금액 합계
    private int deliveryFee;     // 배송비
    private int couponDiscount;  // 쿠폰 할인
    private int pointDiscount;   // 포인트 할인
    private int finalAmount;     // 최종 결제 금액
    // getter, setter

    public int getProductAmount() {
        return productAmount;
    }

    public void setProductAmount(int productAmount) {
        this.productAmount = productAmount;
    }

    public int getDeliveryFee() {
        return deliveryFee;
    }

    public void setDeliveryFee(int deliveryFee) {
        this.deliveryFee = deliveryFee;
    }

    public int getCouponDiscount() {
        return couponDiscount;
    }

    public void setCouponDiscount(int couponDiscount) {
        this.couponDiscount = couponDiscount;
    }

    public int getPointDiscount() {
        return pointDiscount;
    }

    public void setPointDiscount(int pointDiscount) {
        this.pointDiscount = pointDiscount;
    }

    public int getFinalAmount() {
        return finalAmount;
    }

    public void setFinalAmount(int finalAmount) {
        this.finalAmount = finalAmount;
    }
}
