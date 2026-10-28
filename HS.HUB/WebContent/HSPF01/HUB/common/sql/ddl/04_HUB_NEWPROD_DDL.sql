--------------------------------------------------------------------------------
-- 화승HUB 신규제품 프로세스 : 테이블 / 코드 (Tibero)
--
--   대상 스키마 : HSPLATFORM_TEST (테스트) -> HSPLATFORM (운영)
--   선행       : 01_HUB_SOURCING_DDL.sql / 02_HUB_SOURCING_PROC.sql
--                (HUB_CODE_HSPF / HUB_DOC_SEQ_HSPF / HUB_DOC_HIST_HSPF,
--                 UFN_HUB_DOC_NO_HSPF / USP_HUB_HIST_INS_HSPF 를 그대로 쓴다)
--   실행 순서   : 04_HUB_NEWPROD_DDL.sql -> 06_HUB_NEWPROD_FILE.sql -> 05_HUB_NEWPROD_PROC.sql
--                -> /HSPF01/common/frame/sql/ddl/Z_HUB_MENU_NEWPROD.sql
--
--   [업무 흐름]  소싱과 반대 방향이다. 소싱은 기술팀이 시작하고, 신규제품은 공급사가 시작한다.
--     신규 제품 제안(공급사)      : 신규품목 작성 -> 제출
--     승인 관리(구매팀)          : 접수 / 미접수 판단
--     승인 관리(기술팀)          : 접수된 건의 승인 / 미승인 판단
--     신규 제품 제안 현황(전체)  : 공급사·구매팀·기술팀이 진행 단계와 판단 결과를 본다
--
--   [상태 전이]
--     TMP(작성중) --제출--> SUB(접수대기) --접수--> RCV(기술검토) --승인--> APR(승인)
--        ^                    |  |                                  \--미승인--> REJ(미승인)
--        |                    |  \--미접수--> RET(미접수) --재제출--> SUB
--        \----제출취소--------/
--
--     RET(구매팀 미접수)는 공급사가 보완해 다시 낼 수 있다. 소싱의 REJ(반려)와 같은 자리다.
--     REJ(기술팀 미승인)는 종결이다. 다시 제안하려면 새로 작성한다.
--
--   [설계 원칙]  01_HUB_SOURCING_DDL.sql 과 같다.
--     · 신규 테이블 전용. 코드는 HUB_CODE_HSPF 에 MAST_CD = 'NP_STAT' 로 추가한다.
--     · 상태 전이는 프로시저에서 검증한다.
--     · 모든 상태 변경은 HUB_DOC_HIST_HSPF(DOC_TYPE='NP') 에 남긴다.
--     · UPDT_DT 기반 낙관적 락.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 신규 제품 제안 (공급사 작성 -> 구매팀 접수 -> 기술팀 승인)
--------------------------------------------------------------------------------
CREATE TABLE HUB_NP_PROP_HSPF
(
    COMP_ID         VARCHAR(10)     NOT NULL,
    NP_NO           VARCHAR(20)     NOT NULL,
    BP_CD           VARCHAR(20)     NOT NULL,
    PROD_NM         VARCHAR(200)    NOT NULL,
    CAT_CD          VARCHAR(20)     NULL,
    MAKER           VARCHAR(100)    NULL,
    ORIGIN          VARCHAR(50)     NULL,
    MODEL_NO        VARCHAR(100)    NULL,
    UNIT_PRC        NUMBER(18,4)    NULL,
    CURR_CD         VARCHAR(5)      NULL,
    MOQ             NUMBER(18,4)    NULL,
    UOM             VARCHAR(10)     NULL,
    LEAD_TIME       NUMBER(5)       NULL,
    PROD_DESC       VARCHAR(2000)   NULL,
    APPLY_DESC      VARCHAR(1000)   NULL,
    REMARK          VARCHAR(1000)   NULL,
    STAT_CD         VARCHAR(20)     DEFAULT 'TMP' NOT NULL,
    REQ_USR_ID      VARCHAR(30)     NOT NULL,
    SUB_DT          TIMESTAMP(6)    NULL,
    -- 1차 : 구매팀 접수 판단
    RCV_USR_ID      VARCHAR(30)     NULL,
    RCV_DT          TIMESTAMP(6)    NULL,
    RCV_COMMENT     VARCHAR(1000)   NULL,
    -- 2차 : 기술팀 승인 판단
    TECH_USR_ID     VARCHAR(30)     NULL,
    TECH_DT         TIMESTAMP(6)    NULL,
    TECH_COMMENT    VARCHAR(1000)   NULL,
    USE_YN          CHAR(1)         DEFAULT 'Y' NOT NULL,
    INSRT_USR_ID    VARCHAR(30)     NOT NULL,
    INSRT_DT        TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    UPDT_USR_ID     VARCHAR(30)     NOT NULL,
    UPDT_DT         TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_HUB_NP_PROP_HSPF PRIMARY KEY (COMP_ID, NP_NO),
    CONSTRAINT CK_HUB_NP_PROP_STAT CHECK (STAT_CD IN ('TMP', 'SUB', 'RET', 'RCV', 'APR', 'REJ')),
    CONSTRAINT CK_HUB_NP_PROP_USE  CHECK (USE_YN  IN ('Y', 'N')),
    CONSTRAINT CK_HUB_NP_PROP_PRC  CHECK (UNIT_PRC IS NULL OR UNIT_PRC >= 0),
    CONSTRAINT CK_HUB_NP_PROP_MOQ  CHECK (MOQ IS NULL OR MOQ > 0)
);

-- 목록조회(상태/등록일) / 공급사별 조회
CREATE INDEX IX_HUB_NP_PROP_HSPF_01 ON HUB_NP_PROP_HSPF (COMP_ID, STAT_CD, INSRT_DT);
CREATE INDEX IX_HUB_NP_PROP_HSPF_02 ON HUB_NP_PROP_HSPF (COMP_ID, BP_CD, STAT_CD);

COMMENT ON TABLE  HUB_NP_PROP_HSPF              IS '화승HUB 신규제품 제안 (공급사 발의)';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.NP_NO        IS '신규제품 제안번호 NP+YYMM+4자리';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.BP_CD        IS '제안 공급사. 세션 BP_CD 로 고정한다';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.CAT_CD       IS '품목그룹 (HUB_CODE_HSPF MAST_CD=SRC_CAT. 소싱과 같은 코드)';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.LEAD_TIME    IS '납기 리드타임(일)';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.APPLY_DESC   IS '적용 제안 (어느 공정/제품에 쓰면 좋은지)';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.STAT_CD      IS 'TMP:작성중 SUB:접수대기 RET:미접수 RCV:기술검토 APR:승인 REJ:미승인';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.REQ_USR_ID   IS '작성자(공급사 사용자)';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.SUB_DT       IS '제출 일시 (재제출 시 갱신)';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.RCV_USR_ID   IS '접수/미접수 처리자(구매팀)';
COMMENT ON COLUMN HUB_NP_PROP_HSPF.TECH_USR_ID  IS '승인/미승인 처리자(기술팀)';


--------------------------------------------------------------------------------
-- 2. 코드 시드
--------------------------------------------------------------------------------

-- 2-1. 신규제품 제안 상태
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','NP_STAT','TMP','작성중'  ,'b-normal',10,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','NP_STAT','SUB','접수대기','b-wait'  ,20,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','NP_STAT','RET','미접수'  ,'b-urgent',30,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','NP_STAT','RCV','기술검토','b-eval'  ,40,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','NP_STAT','APR','승인'    ,'b-done'  ,50,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','NP_STAT','REJ','미승인'  ,'b-urgent',60,'SYSTEM','SYSTEM');

COMMIT;


--------------------------------------------------------------------------------
-- 3. 확인용 조회
--------------------------------------------------------------------------------
-- SELECT MAST_CD, DTL_CD, DTL_NM, ATTR1, SORT_SEQ FROM HUB_CODE_HSPF
--  WHERE COMP_ID='HSN' AND MAST_CD='NP_STAT' ORDER BY SORT_SEQ;
--   -> 6행


--------------------------------------------------------------------------------
-- 4. 롤백
--------------------------------------------------------------------------------
-- (06_HUB_NEWPROD_FILE.sql 의 롤백을 먼저 실행한다. 첨부 테이블이 FK 로 물려 있다)
-- DELETE FROM HUB_DOC_HIST_HSPF WHERE COMP_ID='HSN' AND DOC_TYPE='NP';
-- DELETE FROM HUB_DOC_SEQ_HSPF  WHERE COMP_ID='HSN' AND DOC_TYPE='NP';
-- DELETE FROM HUB_CODE_HSPF     WHERE COMP_ID='HSN' AND MAST_CD='NP_STAT';
-- DROP TABLE HUB_NP_PROP_HSPF;
-- COMMIT;
