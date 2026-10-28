--------------------------------------------------------------------------------
-- 화승HUB 소싱 프로세스 : 테이블 / 코드 (Tibero)
--
--   대상 스키마 : HSPLATFORM_TEST (테스트) -> HSPLATFORM (운영)
--   실행 순서   : 01_HUB_SOURCING_DDL.sql -> 02_HUB_SOURCING_PROC.sql
--
--   [업무 흐름]
--     소싱센터(기술팀)          : 소싱요청 등록 -> 승인요청
--     승인관리(관리자/구매팀)   : 승인/반려 -> 공급사 소개요청
--     제품소개 및 제안(공급사)  : 소개요청 받은 건에 제품 제안 등록
--
--   [설계 원칙]
--     · 신규 테이블 전용. 기존 테이블(B_DTL_INFO, Z_PGM_HSPF 등)에 행을 추가하지 않는다.
--       코드도 HUB_CODE_HSPF 로 분리해 기존 코드체계와 섞이지 않게 한다.
--     · 컬럼/감사 컬럼 규격은 기존 관례를 따른다.
--       (COMP_ID + 문서번호 PK, INSRT_USR_ID/INSRT_DT/UPDT_USR_ID/UPDT_DT)
--     · 상태 전이는 프로시저에서 검증한다. 화면이 보내는 상태값을 신뢰하지 않는다.
--     · 모든 상태 변경은 HUB_DOC_HIST_HSPF 에 남긴다.
--     · UPDT_DT 기반 낙관적 락으로 동시 수정 유실을 막는다.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. HUB 전용 코드 마스터
--------------------------------------------------------------------------------
CREATE TABLE HUB_CODE_HSPF
(
    COMP_ID         VARCHAR(10)     NOT NULL,
    MAST_CD         VARCHAR(20)     NOT NULL,
    DTL_CD          VARCHAR(20)     NOT NULL,
    DTL_NM          VARCHAR(100)    NOT NULL,
    DTL_NM_ENG      VARCHAR(100)    NULL,
    ATTR1           VARCHAR(50)     NULL,
    SORT_SEQ        NUMBER(5)       DEFAULT 0   NOT NULL,
    USE_YN          CHAR(1)         DEFAULT 'Y' NOT NULL,
    INSRT_USR_ID    VARCHAR(30)     NOT NULL,
    INSRT_DT        TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    UPDT_USR_ID     VARCHAR(30)     NOT NULL,
    UPDT_DT         TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_HUB_CODE_HSPF PRIMARY KEY (COMP_ID, MAST_CD, DTL_CD),
    CONSTRAINT CK_HUB_CODE_USE  CHECK (USE_YN IN ('Y', 'N'))
);

CREATE INDEX IX_HUB_CODE_HSPF_01 ON HUB_CODE_HSPF (COMP_ID, MAST_CD, SORT_SEQ);

COMMENT ON TABLE  HUB_CODE_HSPF          IS '화승HUB 전용 코드 마스터';
COMMENT ON COLUMN HUB_CODE_HSPF.MAST_CD  IS '코드그룹 SRC_STAT/SRC_URG/SRC_CAT/INTRO_STAT/PROP_STAT/PROP_FILE';
COMMENT ON COLUMN HUB_CODE_HSPF.ATTR1    IS '부가속성. 상태코드의 화면 배지 CSS 클래스 등';


--------------------------------------------------------------------------------
-- 2. 문서번호 채번
--    월 단위로 순번을 관리한다. SELECT FOR UPDATE 로 동시 채번을 직렬화한다.
--------------------------------------------------------------------------------
CREATE TABLE HUB_DOC_SEQ_HSPF
(
    COMP_ID         VARCHAR(10)     NOT NULL,
    DOC_TYPE        VARCHAR(10)     NOT NULL,
    YYMM            VARCHAR(4)      NOT NULL,
    LAST_SEQ        NUMBER(6)       DEFAULT 0   NOT NULL,
    UPDT_USR_ID     VARCHAR(30)     NOT NULL,
    UPDT_DT         TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_HUB_DOC_SEQ_HSPF PRIMARY KEY (COMP_ID, DOC_TYPE, YYMM)
);

COMMENT ON TABLE  HUB_DOC_SEQ_HSPF          IS '화승HUB 문서번호 채번';
COMMENT ON COLUMN HUB_DOC_SEQ_HSPF.DOC_TYPE IS '문서구분 SR:소싱요청 / PP:제품제안';
COMMENT ON COLUMN HUB_DOC_SEQ_HSPF.YYMM     IS '채번 기준 연월 YYMM';


--------------------------------------------------------------------------------
-- 3. 소싱 요청 (소싱센터 - 기술팀)
--------------------------------------------------------------------------------
CREATE TABLE HUB_SRC_REQ_HSPF
(
    COMP_ID         VARCHAR(10)     NOT NULL,
    SRC_NO          VARCHAR(20)     NOT NULL,
    TITLE           VARCHAR(200)    NOT NULL,
    CAT_CD          VARCHAR(20)     NULL,
    URG_CD          VARCHAR(20)     DEFAULT 'NORMAL' NOT NULL,
    ITEM_CD         VARCHAR(50)     NULL,
    ITEM_NM         VARCHAR(200)    NULL,
    REQ_QTY         NUMBER(18,4)    NULL,
    UOM             VARCHAR(10)     NULL,
    NEED_DT         DATE            NULL,
    SPEC_DESC       VARCHAR(2000)   NULL,
    REMARK          VARCHAR(1000)   NULL,
    STAT_CD         VARCHAR(20)     DEFAULT 'TMP' NOT NULL,
    REQ_DEPT_CD     VARCHAR(20)     NULL,
    REQ_USR_ID      VARCHAR(30)     NOT NULL,
    REQ_DT          TIMESTAMP(6)    NULL,
    APPR_USR_ID     VARCHAR(30)     NULL,
    APPR_DT         TIMESTAMP(6)    NULL,
    APPR_COMMENT    VARCHAR(1000)   NULL,
    INTRO_DT        TIMESTAMP(6)    NULL,
    USE_YN          CHAR(1)         DEFAULT 'Y' NOT NULL,
    INSRT_USR_ID    VARCHAR(30)     NOT NULL,
    INSRT_DT        TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    UPDT_USR_ID     VARCHAR(30)     NOT NULL,
    UPDT_DT         TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_HUB_SRC_REQ_HSPF PRIMARY KEY (COMP_ID, SRC_NO),
    CONSTRAINT CK_HUB_SRC_REQ_STAT CHECK (STAT_CD IN ('TMP', 'REQ', 'APR', 'REJ', 'INTRO', 'CLS')),
    CONSTRAINT CK_HUB_SRC_REQ_USE  CHECK (USE_YN  IN ('Y', 'N')),
    CONSTRAINT CK_HUB_SRC_REQ_QTY  CHECK (REQ_QTY IS NULL OR REQ_QTY > 0)
);

-- 목록조회(상태/등록일), 담당자별 조회
CREATE INDEX IX_HUB_SRC_REQ_HSPF_01 ON HUB_SRC_REQ_HSPF (COMP_ID, STAT_CD, INSRT_DT);
CREATE INDEX IX_HUB_SRC_REQ_HSPF_02 ON HUB_SRC_REQ_HSPF (COMP_ID, REQ_USR_ID, STAT_CD);

COMMENT ON TABLE  HUB_SRC_REQ_HSPF              IS '화승HUB 소싱요청';
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.SRC_NO       IS '소싱요청번호 SR+YYMM+4자리';
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.CAT_CD       IS '품목그룹 (HUB_CODE_HSPF MAST_CD=SRC_CAT. 원천은 B_DTL_INFO MAST_CD=BI08)';
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.URG_CD       IS '[폐지] 긴급도. 화면/프로시저에서 쓰지 않는다. 신규 행은 DEFAULT NORMAL';
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.STAT_CD      IS 'TMP:임시저장 REQ:승인요청 APR:승인 REJ:반려 INTRO:소개요청 CLS:종결';
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.REQ_USR_ID   IS '요청자(기술팀)';
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.REQ_DT       IS '승인요청 일시';
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.APPR_USR_ID  IS '승인/반려 처리자(구매팀)';
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.INTRO_DT     IS '공급사 소개요청 발송 일시';


--------------------------------------------------------------------------------
-- 4. 공급사 소개요청 (승인관리에서 승인 후 발송)
--------------------------------------------------------------------------------
CREATE TABLE HUB_SRC_INTRO_HSPF
(
    COMP_ID         VARCHAR(10)     NOT NULL,
    SRC_NO          VARCHAR(20)     NOT NULL,
    BP_CD           VARCHAR(20)     NOT NULL,
    INTRO_STAT_CD   VARCHAR(20)     DEFAULT 'REQ' NOT NULL,
    INTRO_DT        TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    INTRO_USR_ID    VARCHAR(30)     NOT NULL,
    DUE_DT          DATE            NULL,
    RESP_DT         TIMESTAMP(6)    NULL,
    REMARK          VARCHAR(1000)   NULL,
    INSRT_USR_ID    VARCHAR(30)     NOT NULL,
    INSRT_DT        TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    UPDT_USR_ID     VARCHAR(30)     NOT NULL,
    UPDT_DT         TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_HUB_SRC_INTRO_HSPF PRIMARY KEY (COMP_ID, SRC_NO, BP_CD),
    CONSTRAINT FK_HUB_SRC_INTRO_HSPF FOREIGN KEY (COMP_ID, SRC_NO)
        REFERENCES HUB_SRC_REQ_HSPF (COMP_ID, SRC_NO),
    CONSTRAINT CK_HUB_SRC_INTRO_STAT CHECK (INTRO_STAT_CD IN ('REQ', 'RCV', 'PROP', 'DECL'))
);

-- 공급사 포털에서 자사 소개요청 조회
CREATE INDEX IX_HUB_SRC_INTRO_HSPF_01 ON HUB_SRC_INTRO_HSPF (COMP_ID, BP_CD, INTRO_STAT_CD);

COMMENT ON TABLE  HUB_SRC_INTRO_HSPF               IS '화승HUB 공급사 소개요청';
COMMENT ON COLUMN HUB_SRC_INTRO_HSPF.INTRO_STAT_CD IS 'REQ:요청 RCV:접수 PROP:제안완료 DECL:포기';
COMMENT ON COLUMN HUB_SRC_INTRO_HSPF.DUE_DT        IS '제안 회신 기한';


--------------------------------------------------------------------------------
-- 5. 제품 제안 (제품소개 및 제안 - 공급사)
--------------------------------------------------------------------------------
CREATE TABLE HUB_PROD_PROP_HSPF
(
    COMP_ID         VARCHAR(10)     NOT NULL,
    PROP_NO         VARCHAR(20)     NOT NULL,
    SRC_NO          VARCHAR(20)     NULL,
    BP_CD           VARCHAR(20)     NOT NULL,
    PROD_NM         VARCHAR(200)    NOT NULL,
    MAKER           VARCHAR(100)    NULL,
    ORIGIN          VARCHAR(50)     NULL,
    MODEL_NO        VARCHAR(100)    NULL,
    UNIT_PRC        NUMBER(18,4)    NULL,
    CURR_CD         VARCHAR(5)      NULL,
    MOQ             NUMBER(18,4)    NULL,
    UOM             VARCHAR(10)     NULL,
    LEAD_TIME       NUMBER(5)       NULL,
    PROP_DESC       VARCHAR(2000)   NULL,
    STAT_CD         VARCHAR(20)     DEFAULT 'TMP' NOT NULL,
    SUB_DT          TIMESTAMP(6)    NULL,
    EVAL_USR_ID     VARCHAR(30)     NULL,
    EVAL_DT         TIMESTAMP(6)    NULL,
    EVAL_COMMENT    VARCHAR(1000)   NULL,
    USE_YN          CHAR(1)         DEFAULT 'Y' NOT NULL,
    INSRT_USR_ID    VARCHAR(30)     NOT NULL,
    INSRT_DT        TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    UPDT_USR_ID     VARCHAR(30)     NOT NULL,
    UPDT_DT         TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_HUB_PROD_PROP_HSPF PRIMARY KEY (COMP_ID, PROP_NO),
    CONSTRAINT CK_HUB_PROD_PROP_STAT CHECK (STAT_CD IN ('TMP', 'SUB', 'EVAL', 'ADP', 'REJ')),
    CONSTRAINT CK_HUB_PROD_PROP_USE  CHECK (USE_YN  IN ('Y', 'N')),
    CONSTRAINT CK_HUB_PROD_PROP_PRC  CHECK (UNIT_PRC IS NULL OR UNIT_PRC >= 0)
);

-- 소싱건별 제안 조회 / 공급사별 제안 조회
CREATE INDEX IX_HUB_PROD_PROP_HSPF_01 ON HUB_PROD_PROP_HSPF (COMP_ID, SRC_NO, STAT_CD);
CREATE INDEX IX_HUB_PROD_PROP_HSPF_02 ON HUB_PROD_PROP_HSPF (COMP_ID, BP_CD, STAT_CD);

COMMENT ON TABLE  HUB_PROD_PROP_HSPF          IS '화승HUB 제품제안';
COMMENT ON COLUMN HUB_PROD_PROP_HSPF.PROP_NO  IS '제안번호 PP+YYMM+4자리';
COMMENT ON COLUMN HUB_PROD_PROP_HSPF.SRC_NO   IS '연관 소싱요청번호. 자발적 제안은 NULL';
COMMENT ON COLUMN HUB_PROD_PROP_HSPF.BP_CD    IS '제안 공급사';
COMMENT ON COLUMN HUB_PROD_PROP_HSPF.STAT_CD  IS 'TMP:작성중 SUB:제출 EVAL:평가중 ADP:채택 REJ:반려';
COMMENT ON COLUMN HUB_PROD_PROP_HSPF.LEAD_TIME IS '납기 리드타임(일)';


--------------------------------------------------------------------------------
-- 6. 제품 제안 첨부 (MSDS / TDS / COA 등)
--------------------------------------------------------------------------------
CREATE TABLE HUB_PROD_PROP_FILE_HSPF
(
    COMP_ID             VARCHAR(10)     NOT NULL,
    PROP_NO             VARCHAR(20)     NOT NULL,
    TYPE_CD             VARCHAR(20)     NOT NULL,
    SEQ                 NUMBER(5)       NOT NULL,
    FILE_NAME           VARCHAR(300)    NOT NULL,
    FILE_IN_SYSTEM_NM   VARCHAR(300)    NOT NULL,
    FILE_SIZE           NUMBER(18)      NULL,
    INSRT_USR_ID        VARCHAR(30)     NOT NULL,
    INSRT_DT            TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    UPDT_USR_ID         VARCHAR(30)     NOT NULL,
    UPDT_DT             TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_HUB_PROD_PROP_FILE_HSPF PRIMARY KEY (COMP_ID, PROP_NO, TYPE_CD, SEQ),
    CONSTRAINT FK_HUB_PROD_PROP_FILE_HSPF FOREIGN KEY (COMP_ID, PROP_NO)
        REFERENCES HUB_PROD_PROP_HSPF (COMP_ID, PROP_NO)
);

COMMENT ON TABLE  HUB_PROD_PROP_FILE_HSPF                   IS '화승HUB 제품제안 첨부파일';
COMMENT ON COLUMN HUB_PROD_PROP_FILE_HSPF.TYPE_CD           IS '첨부구분 (HUB_CODE_HSPF MAST_CD=PROP_FILE)';
COMMENT ON COLUMN HUB_PROD_PROP_FILE_HSPF.FILE_IN_SYSTEM_NM IS '서버 저장 파일명';


--------------------------------------------------------------------------------
-- 7. 상태변경 이력 (감사 추적)
--------------------------------------------------------------------------------
CREATE TABLE HUB_DOC_HIST_HSPF
(
    COMP_ID         VARCHAR(10)     NOT NULL,
    DOC_TYPE        VARCHAR(10)     NOT NULL,
    DOC_NO          VARCHAR(20)     NOT NULL,
    SEQ             NUMBER(6)       NOT NULL,
    ACT_CD          VARCHAR(20)     NOT NULL,
    FR_STAT_CD      VARCHAR(20)     NULL,
    TO_STAT_CD      VARCHAR(20)     NULL,
    ACT_USR_ID      VARCHAR(30)     NOT NULL,
    ACT_DT          TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    ACT_COMMENT     VARCHAR(1000)   NULL,
    CONSTRAINT PK_HUB_DOC_HIST_HSPF PRIMARY KEY (COMP_ID, DOC_TYPE, DOC_NO, SEQ)
);

CREATE INDEX IX_HUB_DOC_HIST_HSPF_01 ON HUB_DOC_HIST_HSPF (COMP_ID, DOC_TYPE, DOC_NO, ACT_DT);

COMMENT ON TABLE  HUB_DOC_HIST_HSPF            IS '화승HUB 문서 상태변경 이력';
COMMENT ON COLUMN HUB_DOC_HIST_HSPF.DOC_TYPE   IS 'SR:소싱요청 PP:제품제안 IN:소개요청';
COMMENT ON COLUMN HUB_DOC_HIST_HSPF.ACT_CD     IS 'I/U/D/SUBMIT/CANCEL/APPROVE/REJECT/INTRO/EVAL';


--------------------------------------------------------------------------------
-- 8. 코드 시드
--------------------------------------------------------------------------------

-- 8-1. 소싱요청 상태
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_STAT','TMP'  ,'임시저장' ,'b-normal',10,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_STAT','REQ'  ,'승인요청' ,'b-wait'  ,20,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_STAT','APR'  ,'승인'     ,'b-done'  ,30,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_STAT','REJ'  ,'반려'     ,'b-urgent',40,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_STAT','INTRO','소개요청' ,'b-eval'  ,50,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_STAT','CLS'  ,'종결'     ,'b-normal',60,'SYSTEM','SYSTEM');

-- 8-2. 긴급도  [폐지]
--      업무에서 쓰지 않기로 했다(RUN_20261001_SRC_URG_OFF.sql 에서 USE_YN='N').
--      기존 문서가 URG_CD 값을 들고 있으므로 행은 지우지 않는다.
--      신규 구축 시에는 아래 3건을 USE_YN='N' 으로 넣어도 된다.
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_URG','URGENT','긴급','b-urgent',10,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_URG','PRIOR' ,'우선','b-prior' ,20,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_URG','NORMAL','일반','b-normal',30,'SYSTEM','SYSTEM');

-- 8-3. 품목그룹 (구 '소싱 카테고리')
--      아래 5개는 초기 시드값이다. 현재는 B_DTL_INFO(MAST_CD=BI08) 의 TA~TH 로 대체되었고
--      이 5개는 USE_YN='N' 으로 내려가 기존 문서의 이름 표시용으로만 남는다.
--      신규 구축 시에는 아래 5건 대신 03_HUB_CODE_ITEM_GRP.sql 을 실행한다.
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_CAT','RAW'  ,'원자재'    ,10,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_CAT','PART' ,'부품'      ,20,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_CAT','EQUIP','설비/기계' ,30,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_CAT','CHEM' ,'화학소재'  ,40,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','SRC_CAT','ETC'  ,'기타'      ,90,'SYSTEM','SYSTEM');

-- 8-4. 소개요청 상태
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','INTRO_STAT','REQ' ,'요청'     ,'b-wait'  ,10,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','INTRO_STAT','RCV' ,'접수'     ,'b-eval'  ,20,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','INTRO_STAT','PROP','제안완료' ,'b-done'  ,30,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','INTRO_STAT','DECL','포기'     ,'b-normal',40,'SYSTEM','SYSTEM');

-- 8-5. 제안 상태
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','PROP_STAT','TMP' ,'작성중'  ,'b-normal',10,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','PROP_STAT','SUB' ,'검토대기','b-wait'  ,20,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','PROP_STAT','EVAL','평가진행','b-eval'  ,30,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','PROP_STAT','ADP' ,'채택'    ,'b-done'  ,40,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,ATTR1,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','PROP_STAT','REJ' ,'반려'    ,'b-urgent',50,'SYSTEM','SYSTEM');

-- 8-6. 첨부 구분
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','PROP_FILE','MSDS','MSDS',10,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','PROP_FILE','TDS' ,'TDS' ,20,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','PROP_FILE','COA' ,'COA' ,30,'SYSTEM','SYSTEM');
INSERT INTO HUB_CODE_HSPF (COMP_ID,MAST_CD,DTL_CD,DTL_NM,SORT_SEQ,INSRT_USR_ID,UPDT_USR_ID)
VALUES ('HSN','PROP_FILE','ETC' ,'기타',90,'SYSTEM','SYSTEM');

COMMIT;


--------------------------------------------------------------------------------
-- 9. 확인용 조회
--------------------------------------------------------------------------------
-- SELECT MAST_CD, DTL_CD, DTL_NM, ATTR1, SORT_SEQ FROM HUB_CODE_HSPF
--  WHERE COMP_ID='HSN' ORDER BY MAST_CD, SORT_SEQ;


--------------------------------------------------------------------------------
-- 10. 롤백 (FK 역순)
--------------------------------------------------------------------------------
-- DROP TABLE HUB_DOC_HIST_HSPF;
-- DROP TABLE HUB_PROD_PROP_FILE_HSPF;
-- DROP TABLE HUB_PROD_PROP_HSPF;
-- DROP TABLE HUB_SRC_INTRO_HSPF;
-- DROP TABLE HUB_SRC_REQ_HSPF;
-- DROP TABLE HUB_DOC_SEQ_HSPF;
-- DROP TABLE HUB_CODE_HSPF;
-- COMMIT;
