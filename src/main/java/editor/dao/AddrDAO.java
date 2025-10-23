package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.AddrVO;
import org.apache.ibatis.session.SqlSession;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class AddrDAO {
    public static AddrVO getAddr(String ar_idx) {
        SqlSession ss = null;
        AddrVO vo = new AddrVO();
        try{
            ss = FactoryService.getFactory().openSession();
            System.out.println(ar_idx);
            vo = ss.selectOne("addr.search", ar_idx);
            System.out.println(vo.getAr_addr1());
        }catch (Exception e){
            e.printStackTrace();
        }finally {
            ss.close();
        }
        return vo;
    }

    public static String getDefaultAddressIdx(String mb_idx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        String ar_idx = ss.selectOne("addr.getDefaultAddressIdx", mb_idx);
        ss.close();
        return ar_idx;
    }

//    구매자의 주소를 가져오는 메서드
    public static AddrVO getBuyerAddressIdx(String mb_idx) {
        SqlSession ss=  FactoryService.getFactory().openSession();
        AddrVO membersAddress = null;

        try {
            // "members.getMemberInfoByIdx" 매퍼 쿼리를 실행하고
            // 그 결과를 MembersVO 객체로 받습니다.
            // Mybatis는 매퍼 XML에 정의된 resultType에 따라 자동으로 매핑합니다.
            membersAddress = ss.selectOne("addr.getBuyerAddressIdx", mb_idx);

        } finally {
            // finally 블록에서 ss.close()를 호출하여 세션을 항상 닫아줍니다.
            ss.close();
        }

        return membersAddress; // MembersVO 객체를 반환합니다.
    }

    public static AddrVO[] getMemberAddress(String mb_idx){
        SqlSession ss=  FactoryService.getFactory().openSession();
        AddrVO[] membersAddress = null;
        List<AddrVO> list = null;
        try{
            list = ss.selectList("addr.address_information", mb_idx);
            membersAddress = new AddrVO[list.size()];
            membersAddress = list.toArray(membersAddress);
        }  finally {
            ss.close();
        }
        return membersAddress;
    }

    // 주소 검증 후 주문에 세팅하기 위한 메서드
    public static AddrVO getByIdxAndMember(String arIdx, String mbIdx) {
        SqlSession ss = FactoryService.getFactory().openSession();
        try {
            Map<String, Object> p = new HashMap<>();
            p.put("ar_idx", arIdx);
            p.put("mb_idx", mbIdx);
            return ss.selectOne("addr.getByIdxAndMember", p);
        } finally {
            ss.close();
        }
    }

}
