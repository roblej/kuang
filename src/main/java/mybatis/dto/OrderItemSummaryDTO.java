package mybatis.dto;

public class OrderItemSummaryDTO {
    private int pdIdx;
    private String name;      // 상품명
    private String label;     // 사이즈
    private String color;     // 색상
    private int quantity;     // 수량

    public int getPdIdx() {
        return pdIdx;
    }

    public void setPdIdx(int pdIdx) {
        this.pdIdx = pdIdx;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getLabel() {
        return label;
    }

    public void setLabel(String label) {
        this.label = label;
    }

    public String getColor() {
        return color;
    }

    public void setColor(String color) {
        this.color = color;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public int getUnitPrice() {
        return unitPrice;
    }

    public void setUnitPrice(int unitPrice) {
        this.unitPrice = unitPrice;
    }

    public int getLineTotal() {
        return lineTotal;
    }

    public void setLineTotal(int lineTotal) {
        this.lineTotal = lineTotal;
    }

    private int unitPrice;    // 단가 (선택)
    private int lineTotal;    // 합계 (선택)
    // getters/setters
}
