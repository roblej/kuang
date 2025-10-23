package editor.dao;

import mybatis.service.FactoryService;
import org.apache.ibatis.session.SqlSession;

public class StockDAO {
    private static final StockDAO instance = new StockDAO();
    public static StockDAO getInstance() { return instance; }

    public static int deleteStock(String pdIdx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt =  ss.delete("stock.deleteStock", pdIdx);
        if(cnt > 0) {
            ss.commit();
        }else{
            ss.rollback();
        }
        return cnt;
    }

    public int decreaseStockByOrder(String orIdx) {
        try (SqlSession ss = FactoryService.getFactory().openSession(true)) {
            return ss.update("stock.decreaseStockByOrder", orIdx); // 네임스페이스/ID 맞춰서
        }
    }
}
