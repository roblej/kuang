package mybatis.vo;

import java.sql.Timestamp;

public class PasswordResetTokenVO {
    private Long prt_id;          // PK
    private String mb_idx;        // 회원 FK (프로젝트 룰 따라 String)
    private String token;         // 해시 토큰
    private Timestamp expires_at; // 만료 시간
    private boolean used;         // 사용 여부
    private Timestamp created_at; // 생성 시간

    public Long getPrt_id() {
        return prt_id;
    }

    public void setPrt_id(Long prt_id) {
        this.prt_id = prt_id;
    }

    public String getMb_idx() {
        return mb_idx;
    }

    public void setMb_idx(String mb_idx) {
        this.mb_idx = mb_idx;
    }

    public String getToken() {
        return token;
    }

    public void setToken(String token) {
        this.token = token;
    }

    public Timestamp getExpires_at() {
        return expires_at;
    }

    public void setExpires_at(Timestamp expires_at) {
        this.expires_at = expires_at;
    }

    public boolean isUsed() {
        return used;
    }

    public void setUsed(boolean used) {
        this.used = used;
    }

    public Timestamp getCreated_at() {
        return created_at;
    }

    public void setCreated_at(Timestamp created_at) {
        this.created_at = created_at;
    }
}

