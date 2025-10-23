package editor.action.customer.Login;

import editor.action.Action;
import editor.dao.CouponDAO;
import editor.dao.MembersDAO;
import editor.util.Passwords;
import mybatis.vo.MembersVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class MemberJoinAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        // 1) 파라미터 수집
        String name = request.getParameter("mb_name"); //이름
        String id = request.getParameter("mb_id");
        String password = request.getParameter("mb_pwd"); // RAW (local일 때만 의미)
        String email = request.getParameter("mb_email");
        String phone = request.getParameter("mb_phone");
        String gender = request.getParameter("mb_gender");
        String birth = request.getParameter("mb_birth");
        String ip = request.getRemoteAddr();
        String ar_addr1 = request.getParameter("ar_addr1");
        String ar_addr2 = request.getParameter("ar_addr2");
        String ar_zip_code  = request.getParameter("ar_zip_code");
        String ar_name = request.getParameter("mb_name");
        String ar_phone =  request.getParameter("mb_phone");

        String join_type = request.getParameter("join_type");
        if (join_type == null) join_type = "local"; // 기본값
        String sns_id = request.getParameter("sns_id");

        // 2) 저장할 비밀번호(해시) 준비
        String passwordToSave;
        if ("local".equalsIgnoreCase(join_type)) {
            // 사용자가 입력한 비밀번호를 해시
            passwordToSave = Passwords.hash(password);
        } else {
            // SNS 최초 가입 시 NOT NULL 컬럼을 맞추기 위한 임시 랜덤 해시(로그인에 쓰지 않음)
            String random = java.util.UUID.randomUUID().toString();
            passwordToSave = Passwords.hash(random);
            // 내부용 mb_id가 비어있을 수 있으니 최소한 식별 가능한 값으로 채움
            if (id == null) {
                id = (email != null) ? email : sns_id;
            }
        }

        // 3) INSERT
        MembersDAO.add(
                name, id, passwordToSave, gender, email, phone, birth, ip,
                ar_addr1, ar_addr2, ar_zip_code, ar_name, ar_phone, join_type, sns_id
        );

        // 4) 생성된 회원의 mb_idx 확보
        String mbIdxStr = null;
        try {
            if ("local".equalsIgnoreCase(join_type)) {
                // 안전한 재조회: name+email 후보에서 id 일치로 특정
                List<MembersVO> list = MembersDAO.findByNameAndEmail(name, email);
                if (list != null) {
                    for (MembersVO m : list) {
                        if (m != null && id.equals(m.getMb_id())) {
                            mbIdxStr = m.getMb_idx();
                            break;
                        }
                    }
                }
            } else {
                // SNS: (join_type, sns_id)로 단건 조회
                MembersVO created = MembersDAO.getInstance().getMemberBySnsId(sns_id);
                if (created != null) mbIdxStr = created.getMb_idx();
            }
        } catch (Exception e) {
            // 가입 자체는 성공해야 하므로 예외는 로깅만
            e.printStackTrace();
        }

        // 5) 쿠폰 발급 (실패해도 가입 흐름은 유지)
        try {
            if (mbIdxStr != null && !mbIdxStr.isEmpty()) {
                long mbIdx = Long.parseLong(mbIdxStr);
                CouponDAO.issueOnSignup(mbIdx);
            } else {
                System.out.println("[MemberJoinAction] mb_idx를 못찾음(쿠폰 발급 스킵)");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // 6) 완료 후 로그인 페이지로
        return "/Controller?type=loginpage";
    }
}