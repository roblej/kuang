package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.MemoVO;
import org.apache.ibatis.session.SqlSession;

public class MemoDAO {

    // 2) 메모 저장 (있으면 UPDATE, 없으면 INSERT)
    public static void saveMemo(MemoVO vo) {
        SqlSession ss = null;

        try {
            ss = FactoryService.getFactory().openSession();

            int count = ss.selectOne("memo.countMemoByMbIdx", vo.getMb_idx());
            System.out.println("기존 메모 개수 pos:memoDAO: " + count);

            int result = 0;
            if (count > 0) {
                result = ss.update("memo.updateMemo", vo);
                System.out.println("업데이트 수행됨, 반영 행 수: " + result);
            } else {
                result = ss.insert("memo.insertMemo", vo);
                System.out.println("삽입 수행됨, 반영 행 수: " + result);
            }

            ss.commit();
        } finally {
            if (ss != null) ss.close();
        }
    }


    //메모 가져오기
    public static String getMemoByMbIdx(String mb_idx) {
        SqlSession ss = null;
        String memo = null;
        try {
            ss = FactoryService.getFactory().openSession();
            memo = ss.selectOne("memo.getMemoByMbIdx", mb_idx);
        } finally {
            if (ss != null)
                ss.close();
        }
        return memo;
    }

}
