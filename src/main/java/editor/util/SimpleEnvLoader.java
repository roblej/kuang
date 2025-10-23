package editor.util;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

/**
 * 간단한 .env 파일 로더
 * 외부 라이브러리 없이 .env 파일을 읽어서 환경변수로 설정
 */
public class SimpleEnvLoader {
    
    private static Map<String, String> envMap = new HashMap<>();
    private static boolean loaded = false;
    
    /**
     * .env 파일을 로드하고 메모리에 저장
     */
    public static synchronized void loadEnv() {
        if (loaded) {
            return;
        }
        
        File envFile = new File(".env");
        if (!envFile.exists()) {
            System.out.println("[SimpleEnvLoader] .env 파일이 없습니다. 시스템 환경변수만 사용합니다.");
            loaded = true;
            return;
        }
        
        try (BufferedReader reader = new BufferedReader(new FileReader(envFile))) {
            String line;
            while ((line = reader.readLine()) != null) {
                line = line.trim();
                
                // 빈 줄이나 주석 무시
                if (line.isEmpty() || line.startsWith("#")) {
                    continue;
                }
                
                // KEY=VALUE 형태 파싱
                int equalIndex = line.indexOf('=');
                if (equalIndex > 0) {
                    String key = line.substring(0, equalIndex).trim();
                    String value = line.substring(equalIndex + 1).trim();
                    
                    // 따옴표 제거
                    if ((value.startsWith("\"") && value.endsWith("\"")) ||
                        (value.startsWith("'") && value.endsWith("'"))) {
                        value = value.substring(1, value.length() - 1);
                    }
                    
                    envMap.put(key, value);
                }
            }
            
            loaded = true;
            System.out.println("[SimpleEnvLoader] .env 파일 로드 완료 (" + envMap.size() + "개 변수)");
            
        } catch (IOException e) {
            System.err.println("[SimpleEnvLoader] .env 파일 읽기 실패: " + e.getMessage());
            loaded = true; // 실패해도 계속 진행
        }
    }
    
    /**
     * 환경변수 값을 가져옴 (시스템 환경변수 우선, .env 파일 차순)
     * @param key 환경변수 키
     * @return 환경변수 값, 없으면 null
     */
    public static String getEnv(String key) {
        // 시스템 환경변수 먼저 확인
        String value = System.getenv(key);
        if (value != null) {
            return value;
        }
        
        // .env 파일에서 로드된 값 확인
        return envMap.get(key);
    }
    
    /**
     * 환경변수 값을 가져옴 (기본값 제공)
     * @param key 환경변수 키
     * @param defaultValue 기본값
     * @return 환경변수 값 또는 기본값
     */
    public static String getEnv(String key, String defaultValue) {
        String value = getEnv(key);
        return value != null ? value : defaultValue;
    }
}
