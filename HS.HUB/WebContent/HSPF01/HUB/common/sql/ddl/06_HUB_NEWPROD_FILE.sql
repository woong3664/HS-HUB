--------------------------------------------------------------------------------
-- 화승HUB 신규제품 프로세스 : 첨부파일 (MSDS / TDS / COA) (Tibero)
--
--   선행 : 04_HUB_NEWPROD_DDL.sql
--   실행 순서 : 04_HUB_NEWPROD_DDL.sql -> 06_HUB_NEWPROD_FILE.sql -> 05_HUB_NEWPROD_PROC.sql
--     05 의 목록 커서가 이 테이블(MSDS/TDS/COA 보유 여부)을 읽으므로 06 을 먼저 만든다.
--     05 를 이미 실행했다면 06 실행 후 05 를 한 번 더 실행한다(CREATE OR REPLACE).
--
--   소싱 현황(제품제안) 첨부 HUB_PROD_PROP_FILE_HSPF / USP_HUB_PROD_PROP_FILE_HSPF 와
--   같은 구조다. 첨부 구분 코드도 같은 것(HUB_CODE_HSPF MAST_CD = 'PROP_FILE')을 쓴다.
--
--   [첨부 변경 가능 상태]
--     작성중(TMP) / 미접수(RET) 만. 미접수는 공급사가 보완해 재제출하는 상태라
--     서류를 바꿀 수 있어야 한다. 제출 이후에는 구매팀·기술팀 판단 근거가
--     흔들리면 안 되므로 바꿀 수 없다.
--
--   [조회 범위]  USP_HUB_NP_PROP_HSPF 와 같다.
--     공급사 : 자사 제안의 첨부만     사내 : 작성중을 제외한 제안의 첨부
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 신규 제품 제안 첨부
--------------------------------------------------------------------------------
CREATE TABLE HUB_NP_PROP_FILE_HSPF
(
    COMP_ID             VARCHAR(10)     NOT NULL,
    NP_NO               VARCHAR(20)     NOT NULL,
    TYPE_CD             VARCHAR(20)     NOT NULL,
    SEQ                 NUMBER(5)       NOT NULL,
    FILE_NAME           VARCHAR(300)    NOT NULL,
    FILE_IN_SYSTEM_NM   VARCHAR(300)    NOT NULL,
    FILE_SIZE           NUMBER(18)      NULL,
    INSRT_USR_ID        VARCHAR(30)     NOT NULL,
    INSRT_DT            TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    UPDT_USR_ID         VARCHAR(30)     NOT NULL,
    UPDT_DT             TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_HUB_NP_PROP_FILE_HSPF PRIMARY KEY (COMP_ID, NP_NO, TYPE_CD, SEQ),
    CONSTRAINT FK_HUB_NP_PROP_FILE_HSPF FOREIGN KEY (COMP_ID, NP_NO)
        REFERENCES HUB_NP_PROP_HSPF (COMP_ID, NP_NO)
);

COMMENT ON TABLE  HUB_NP_PROP_FILE_HSPF                   IS '화승HUB 신규제품 제안 첨부파일';
COMMENT ON COLUMN HUB_NP_PROP_FILE_HSPF.TYPE_CD           IS '첨부구분 (HUB_CODE_HSPF MAST_CD=PROP_FILE : MSDS/TDS/COA/ETC)';
COMMENT ON COLUMN HUB_NP_PROP_FILE_HSPF.FILE_IN_SYSTEM_NM IS '서버 저장 파일명';


--------------------------------------------------------------------------------
-- 2. 첨부 프로시저
--
--   V_TYPE : S  목록   I  등록   D  삭제
--   파라미터 구성은 USP_HUB_PROD_PROP_FILE_HSPF 와 같다(첫 키만 NP_NO).
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE USP_HUB_NP_PROP_FILE_HSPF
(
    V_COMP_ID   IN  VARCHAR,
    V_TYPE      IN  VARCHAR,
    V_USR_ID    IN  VARCHAR,
    V_ROLE_CD   IN  VARCHAR,
    V_MY_BP_CD  IN  VARCHAR,
    V_NP_NO     IN  VARCHAR,
    V_TYPE_CD   IN  VARCHAR,
    V_SEQ       IN  VARCHAR,
    V_FILE_NM   IN  VARCHAR,
    V_SYS_NM    IN  VARCHAR,
    V_FILE_SIZE IN  VARCHAR,
    V_OUT_SEQ   OUT VARCHAR,
    V_CURSOR    OUT SYS_REFCURSOR
)
IS
    L_STAT      VARCHAR(20);
    L_BP        VARCHAR(20);
    L_SEQ       NUMBER(5);
    L_CNT       NUMBER;
    L_SUPP_YN   VARCHAR(1);
BEGIN
    V_OUT_SEQ := NULL;
    -- BOOLEAN 이 아니라 VARCHAR 플래그를 쓰는 이유(SQL 문에서 참조)와
    -- NULL 롤을 공급사로 취급하는 이유는 USP_HUB_PROD_PROP_HSPF 주석 참고.
    IF NVL(V_ROLE_CD, 'X') IN ('AD', 'HUB_TECH') THEN
        L_SUPP_YN := 'N';
    ELSE
        L_SUPP_YN := 'Y';
    END IF;

    IF V_TYPE = 'S' THEN
        OPEN V_CURSOR FOR
            SELECT F.COMP_ID, F.NP_NO, F.TYPE_CD,
                   C.DTL_NM                                   AS TYPE_NM,
                   F.SEQ, F.FILE_NAME, F.FILE_IN_SYSTEM_NM, F.FILE_SIZE,
                   F.INSRT_USR_ID,
                   TO_CHAR(F.INSRT_DT, 'YYYY-MM-DD HH24:MI')  AS INSRT_DT
              FROM HUB_NP_PROP_FILE_HSPF F
                   INNER JOIN HUB_NP_PROP_HSPF P
                     ON P.COMP_ID = F.COMP_ID AND P.NP_NO = F.NP_NO
                   LEFT OUTER JOIN HUB_CODE_HSPF C
                     ON C.COMP_ID = F.COMP_ID AND C.MAST_CD = 'PROP_FILE' AND C.DTL_CD = F.TYPE_CD
             WHERE F.COMP_ID = V_COMP_ID
               AND F.NP_NO   = V_NP_NO
               AND P.USE_YN  = 'Y'
               -- 공급사는 자사 건만, 사내는 작성중이 아닌 건만 (목록 조회와 같은 범위)
               AND (   (L_SUPP_YN = 'Y' AND P.BP_CD = V_MY_BP_CD)
                    OR (L_SUPP_YN = 'N' AND P.STAT_CD <> 'TMP'))
             ORDER BY C.SORT_SEQ, F.TYPE_CD, F.SEQ;

    ELSIF V_TYPE IN ('I', 'D') THEN
        -- 첨부 변경은 작성한 공급사만. 사내는 다운로드만 한다.
        IF L_SUPP_YN = 'N' THEN
            RAISE_APPLICATION_ERROR(-20004, '첨부는 제안한 공급사만 변경할 수 있습니다.');
        END IF;

        BEGIN
            SELECT STAT_CD, BP_CD INTO L_STAT, L_BP
              FROM HUB_NP_PROP_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO
               AND USE_YN  = 'Y'
               FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20002, '신규 제품 제안 ' || V_NP_NO || ' 을(를) 찾을 수 없습니다.');
        END;

        IF NVL(L_BP, '~NONE~') <> NVL(V_MY_BP_CD, '~MINE~') THEN
            RAISE_APPLICATION_ERROR(-20004, '자사 제안만 처리할 수 있습니다.');
        END IF;

        IF L_STAT NOT IN ('TMP', 'RET') THEN
            RAISE_APPLICATION_ERROR(-20003, '작성중 또는 미접수 상태만 첨부를 변경할 수 있습니다. (현재: ' || L_STAT || ')');
        END IF;

        IF V_TYPE = 'I' THEN
            IF V_FILE_NM IS NULL OR TRIM(V_FILE_NM) = '' OR V_SYS_NM IS NULL OR TRIM(V_SYS_NM) = '' THEN
                RAISE_APPLICATION_ERROR(-20001, '파일 정보가 올바르지 않습니다.');
            END IF;

            SELECT COUNT(*) INTO L_CNT
              FROM HUB_CODE_HSPF
             WHERE COMP_ID = V_COMP_ID AND MAST_CD = 'PROP_FILE' AND DTL_CD = V_TYPE_CD AND USE_YN = 'Y';
            IF L_CNT = 0 THEN
                RAISE_APPLICATION_ERROR(-20001, '첨부 구분이 올바르지 않습니다: ' || V_TYPE_CD);
            END IF;

            SELECT NVL(MAX(SEQ), 0) + 1 INTO L_SEQ
              FROM HUB_NP_PROP_FILE_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO
               AND TYPE_CD = V_TYPE_CD;

            INSERT INTO HUB_NP_PROP_FILE_HSPF
                (COMP_ID, NP_NO, TYPE_CD, SEQ, FILE_NAME, FILE_IN_SYSTEM_NM, FILE_SIZE,
                 INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
            VALUES
                (V_COMP_ID, V_NP_NO, V_TYPE_CD, L_SEQ, V_FILE_NM, V_SYS_NM,
                 TO_NUMBER(NULLIF(V_FILE_SIZE, '')),
                 UPPER(V_USR_ID), SYSTIMESTAMP, UPPER(V_USR_ID), SYSTIMESTAMP);

            V_OUT_SEQ := TO_CHAR(L_SEQ);
        ELSE
            DELETE FROM HUB_NP_PROP_FILE_HSPF
             WHERE COMP_ID = V_COMP_ID
               AND NP_NO   = V_NP_NO
               AND TYPE_CD = V_TYPE_CD
               AND SEQ     = TO_NUMBER(V_SEQ);

            IF SQL%ROWCOUNT = 0 THEN
                RAISE_APPLICATION_ERROR(-20002, '삭제할 첨부를 찾을 수 없습니다.');
            END IF;
        END IF;

    ELSE
        RAISE_APPLICATION_ERROR(-20001, '처리구분(V_TYPE)이 올바르지 않습니다: ' || V_TYPE);
    END IF;
END;
/


--------------------------------------------------------------------------------
-- 3. 컴파일 오류 확인
--------------------------------------------------------------------------------
-- SELECT NAME, TYPE, LINE, POSITION, TEXT FROM ALL_ERRORS
--  WHERE OWNER = USER AND NAME = 'USP_HUB_NP_PROP_FILE_HSPF'
--  ORDER BY LINE;


--------------------------------------------------------------------------------
-- 4. 롤백
--------------------------------------------------------------------------------
-- DROP PROCEDURE USP_HUB_NP_PROP_FILE_HSPF;
-- DROP TABLE HUB_NP_PROP_FILE_HSPF;
