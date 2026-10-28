--------------------------------------------------------------------------------
-- 화승 HUB 신규 메뉴 관리 테이블 (Tibero)
--
--   대상 스키마 : HSPLATFORM (운영) / HSPLATFORM_TEST (테스트)
--   참고 화면   : /HSPF01/화승HUB_R3.html  (사이드바 nav 구성)
--
--   기존 Z_PGM_HSPF + Z_MODULE_HSPF + Z_AUTH_HSPF 3개 테이블 조합을
--   Z_HUB_MENU_HSPF(메뉴 마스터) + Z_HUB_MENU_AUTH_HSPF(메뉴 권한) 2개로 재설계.
--
--   [기존 대비 변경점]
--     1) IDX/PARENT_IDX 숫자 시퀀스 -> MENU_ID/UP_MENU_ID 문자 자연키
--        (수동 채번/중복 IDX 문제 제거. 기존 Z_PGM_HSPF 에는 IDX 49/85/140 등 중복 존재)
--     2) MODULE_CD 조인 + FILE_TYPE 문자열 조립 -> MENU_URL 에 전체 경로 직접 저장
--        (Z_MODULE_HSPF 조인 불필요, 경로 예외 케이스를 SQL 로 분기할 필요 없음)
--     3) MENU_TYPE 에 SECTION 타입 신설 -> R3 사이드바의 섹션 구분자(홈/업무/협업/관리) 표현
--     4) ICON_CLS 컬럼 신설 -> MenuList.jsp 에 하드코딩돼 있던 PGM_ID 별 아이콘 분기 제거
--     5) BADGE_KEY 컬럼 신설 -> R3 의 승인 건수 배지 같은 카운트 표시를 메뉴 데이터로 관리
--     6) READY_YN 컬럼 신설 -> 화면 미구축 메뉴를 트리에 노출하되 클릭 시 안내 처리
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 메뉴 마스터
--------------------------------------------------------------------------------
CREATE TABLE Z_HUB_MENU_HSPF
(
    COMP_ID         VARCHAR(10)     NOT NULL,
    MENU_ID         VARCHAR(50)     NOT NULL,
    MENU_NM         VARCHAR(100)    NOT NULL,
    UP_MENU_ID      VARCHAR(50)     NULL,
    MENU_LVL        NUMBER(2)       DEFAULT 1   NOT NULL,
    SORT_SEQ        NUMBER(5)       DEFAULT 0   NOT NULL,
    MENU_TYPE       VARCHAR(10)     DEFAULT 'MENU'  NOT NULL,
    MENU_URL        VARCHAR(300)    NULL,
    ICON_CLS        VARCHAR(50)     NULL,
    BADGE_KEY       VARCHAR(30)     NULL,
    READY_YN        CHAR(1)         DEFAULT 'N' NOT NULL,
    USE_YN          CHAR(1)         DEFAULT 'Y' NOT NULL,
    DESCR           VARCHAR(300)    NULL,
    INSRT_USR_ID    VARCHAR(30)     NOT NULL,
    INSRT_DT        TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    UPDT_USR_ID     VARCHAR(30)     NOT NULL,
    UPDT_DT         TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_Z_HUB_MENU_HSPF PRIMARY KEY (COMP_ID, MENU_ID),
    CONSTRAINT CK_Z_HUB_MENU_TYPE  CHECK (MENU_TYPE IN ('SECTION', 'MENU', 'PGM', 'LINK')),
    CONSTRAINT CK_Z_HUB_MENU_READY CHECK (READY_YN IN ('Y', 'N')),
    CONSTRAINT CK_Z_HUB_MENU_USE   CHECK (USE_YN   IN ('Y', 'N'))
);

-- 상위 메뉴 기준 자식 조회(트리 lazy load)용
CREATE INDEX IX_Z_HUB_MENU_HSPF_01 ON Z_HUB_MENU_HSPF (COMP_ID, UP_MENU_ID, SORT_SEQ);

COMMENT ON TABLE  Z_HUB_MENU_HSPF             IS '화승HUB 메뉴 마스터';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.COMP_ID     IS '회사코드';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.MENU_ID     IS '메뉴ID (자연키)';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.MENU_NM     IS '메뉴명';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.UP_MENU_ID  IS '상위 메뉴ID (최상위는 NULL)';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.MENU_LVL    IS '메뉴 레벨 (1:섹션, 2:메뉴, 3:하위메뉴)';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.SORT_SEQ    IS '동일 레벨 내 정렬순서';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.MENU_TYPE   IS '메뉴구분 SECTION:섹션구분자 / MENU:중간메뉴 / PGM:화면 / LINK:외부링크';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.MENU_URL    IS '화면 전체경로. SECTION/MENU 는 NULL';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.ICON_CLS    IS '아이콘 CSS 클래스 (FontAwesome)';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.BADGE_KEY   IS '배지 카운트 조회 키 (미사용 시 NULL)';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.READY_YN    IS '화면 구축완료 여부. N 이면 트리에는 보이되 클릭 시 준비중 안내';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.USE_YN      IS '사용여부';
COMMENT ON COLUMN Z_HUB_MENU_HSPF.DESCR       IS '비고';


--------------------------------------------------------------------------------
-- 2. 메뉴 권한 (롤별)
--------------------------------------------------------------------------------
CREATE TABLE Z_HUB_MENU_AUTH_HSPF
(
    COMP_ID         VARCHAR(10)     NOT NULL,
    ROLE_CD         VARCHAR(20)     NOT NULL,
    MENU_ID         VARCHAR(50)     NOT NULL,
    READ_YN         CHAR(1)         DEFAULT 'Y' NOT NULL,
    WRITE_YN        CHAR(1)         DEFAULT 'N' NOT NULL,
    APPR_YN         CHAR(1)         DEFAULT 'N' NOT NULL,
    USE_YN          CHAR(1)         DEFAULT 'Y' NOT NULL,
    INSRT_USR_ID    VARCHAR(30)     NOT NULL,
    INSRT_DT        TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    UPDT_USR_ID     VARCHAR(30)     NOT NULL,
    UPDT_DT         TIMESTAMP(6)    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT PK_Z_HUB_MENU_AUTH_HSPF PRIMARY KEY (COMP_ID, ROLE_CD, MENU_ID),
    CONSTRAINT FK_Z_HUB_MENU_AUTH_HSPF FOREIGN KEY (COMP_ID, MENU_ID)
        REFERENCES Z_HUB_MENU_HSPF (COMP_ID, MENU_ID),
    CONSTRAINT CK_Z_HUB_AUTH_READ  CHECK (READ_YN  IN ('Y', 'N')),
    CONSTRAINT CK_Z_HUB_AUTH_WRITE CHECK (WRITE_YN IN ('Y', 'N')),
    CONSTRAINT CK_Z_HUB_AUTH_APPR  CHECK (APPR_YN  IN ('Y', 'N')),
    CONSTRAINT CK_Z_HUB_AUTH_USE   CHECK (USE_YN   IN ('Y', 'N'))
);

-- 로그인 롤 기준 메뉴 조회용
CREATE INDEX IX_Z_HUB_MENU_AUTH_HSPF_01 ON Z_HUB_MENU_AUTH_HSPF (COMP_ID, ROLE_CD, MENU_ID);

COMMENT ON TABLE  Z_HUB_MENU_AUTH_HSPF          IS '화승HUB 메뉴 권한';
COMMENT ON COLUMN Z_HUB_MENU_AUTH_HSPF.COMP_ID  IS '회사코드';
COMMENT ON COLUMN Z_HUB_MENU_AUTH_HSPF.ROLE_CD  IS '롤코드 (Z_ROLE_HSPF)';
COMMENT ON COLUMN Z_HUB_MENU_AUTH_HSPF.MENU_ID  IS '메뉴ID (Z_HUB_MENU_HSPF)';
COMMENT ON COLUMN Z_HUB_MENU_AUTH_HSPF.READ_YN  IS '조회 권한';
COMMENT ON COLUMN Z_HUB_MENU_AUTH_HSPF.WRITE_YN IS '등록/수정 권한';
COMMENT ON COLUMN Z_HUB_MENU_AUTH_HSPF.APPR_YN  IS '승인 권한';
COMMENT ON COLUMN Z_HUB_MENU_AUTH_HSPF.USE_YN   IS '사용여부';


--------------------------------------------------------------------------------
-- 3. 롤 마스터 보완
--    R3 의 권한 시뮬레이션 3개 페르소나 중 '기술연구소' 에 해당하는 롤이 없어 신규 등록.
--    관리자(AD), 공급사(SU) 는 Z_ROLE_HSPF 에 이미 존재.
--------------------------------------------------------------------------------
INSERT INTO Z_ROLE_HSPF (COMP_ID, ROLE_CD, ROLE_NM, INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
SELECT 'HSN', 'HUB_TECH', '기술연구소', 'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP
  FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM Z_ROLE_HSPF WHERE COMP_ID = 'HSN' AND ROLE_CD = 'HUB_TECH');


--------------------------------------------------------------------------------
-- 4. 메뉴 구성 시드 (화승HUB_R3.html 사이드바 기준)
--    메뉴 안의 하위 구성(3레벨)은 확정 후 별도 추가.
--------------------------------------------------------------------------------

-- 4-1. 섹션 (LVL 1)
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_HOME',   '홈',   NULL, 1, 10, 'SECTION', NULL, NULL, NULL, 'Y', 'Y', 'R3 nav-sec: 홈',   'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_WORK',   '업무', NULL, 1, 20, 'SECTION', NULL, NULL, NULL, 'Y', 'Y', 'R3 nav-sec: 업무', 'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_COLLAB', '협업', NULL, 1, 30, 'SECTION', NULL, NULL, NULL, 'Y', 'Y', 'R3 nav-sec: 협업', 'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_ADMIN',  '관리', NULL, 1, 40, 'SECTION', NULL, NULL, NULL, 'Y', 'Y', 'R3 nav-sec: 관리', 'SYSTEM', 'SYSTEM');

-- 4-2. 홈 (LVL 2)
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_WORKPLACE', '마이워크플레이스', 'HUB_HOME', 2, 10, 'PGM',
        '/HSPF01/HUB/home/hub_workplace/HUB_WORKPLACE.jsp', 'fa-home', NULL, 'N', 'Y',
        'R3 page=home. 핀 메뉴/할일/메모/활동피드', 'SYSTEM', 'SYSTEM');

-- 4-3. 업무 (LVL 2)
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_DASHBOARD', '통합 대시보드', 'HUB_WORK', 2, 10, 'PGM',
        '/HSPF01/HUB/work/hub_dashboard/HUB_DASHBOARD.jsp', 'fa-th-large', NULL, 'N', 'Y',
        'R3 page=dash. KPI/차트', 'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_WORKFLOW', 'HUB 워크플로우', 'HUB_WORK', 2, 20, 'PGM',
        '/HSPF01/HUB/work/hub_workflow/HUB_WORKFLOW.jsp', 'fa-sitemap', NULL, 'Y', 'Y',
        'R3 page=flow. 6단계 소싱 프로세스. 화면 구축완료', 'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_PRODUCT', '제품 소개 및 제안', 'HUB_WORK', 2, 30, 'PGM',
        '/HSPF01/HUB/work/hub_product/HUB_PRODUCT.jsp', 'fa-cube', NULL, 'Y', 'Y',
        'R3 page=prod. 공급사 제안 접수/평가. 화면 구축완료', 'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_SOURCING', '소싱 센터', 'HUB_WORK', 2, 40, 'PGM',
        '/HSPF01/HUB/work/hub_sourcing/HUB_SOURCING.jsp', 'fa-bullseye', NULL, 'Y', 'Y',
        'R3 page=src. 기술팀 소싱요청. 화면 구축완료', 'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_SUPPLIER', '공급망 인벤토리', 'HUB_WORK', 2, 50, 'PGM',
        '/HSPF01/HUB/work/hub_supplier/HUB_SUPPLIER.jsp', 'fa-building', NULL, 'N', 'Y',
        'R3 page=sup. 공급사 프로필/재무', 'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_APPROVAL', '승인 관리', 'HUB_WORK', 2, 60, 'PGM',
        '/HSPF01/HUB/work/hub_approval/HUB_APPROVAL.jsp', 'fa-inbox', 'APPR_WAIT', 'Y', 'Y',
        'R3 page=appr. 소싱요청 승인 및 공급사 소개요청. 화면 구축완료', 'SYSTEM', 'SYSTEM');

-- 4-4. 협업 (LVL 2)
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_CHAT', '실시간 채팅', 'HUB_COLLAB', 2, 10, 'PGM',
        '/HSPF01/HUB/collab/hub_chat/HUB_CHAT.jsp', 'fa-comments', 'CHAT_UNREAD', 'N', 'Y',
        'R3 page=chat. 채널형 메신저', 'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_CALENDAR', '일정 관리', 'HUB_COLLAB', 2, 20, 'PGM',
        '/HSPF01/HUB/collab/hub_calendar/HUB_CALENDAR.jsp', 'fa-calendar', NULL, 'N', 'Y',
        'R3 page=cal. 월간 캘린더', 'SYSTEM', 'SYSTEM');
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_SURVEY', '서베이', 'HUB_COLLAB', 2, 30, 'PGM',
        '/HSPF01/HUB/collab/hub_survey/HUB_SURVEY.jsp', 'fa-list-alt', NULL, 'N', 'Y',
        'R3 page=survey. 설문 배포/집계', 'SYSTEM', 'SYSTEM');

-- 4-5. 관리 (LVL 2)
INSERT INTO Z_HUB_MENU_HSPF (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR, INSRT_USR_ID, UPDT_USR_ID)
VALUES ('HSN', 'HUB_PERM', '권한 관리', 'HUB_ADMIN', 2, 10, 'PGM',
        '/HSPF01/HUB/admin/hub_perm/HUB_PERM.jsp', 'fa-shield', NULL, 'N', 'Y',
        'R3 page=perm. 롤x메뉴 권한 매트릭스', 'SYSTEM', 'SYSTEM');


--------------------------------------------------------------------------------
-- 5. 메뉴 권한 시드 (R3 roleMeta 기준)
--------------------------------------------------------------------------------

-- 5-1. AD(관리자) : 전체 메뉴
INSERT INTO Z_HUB_MENU_AUTH_HSPF (COMP_ID, ROLE_CD, MENU_ID, READ_YN, WRITE_YN, APPR_YN, USE_YN, INSRT_USR_ID, UPDT_USR_ID)
SELECT COMP_ID, 'AD', MENU_ID, 'Y', 'Y', 'Y', 'Y', 'SYSTEM', 'SYSTEM'
  FROM Z_HUB_MENU_HSPF
 WHERE COMP_ID = 'HSN' AND MENU_TYPE <> 'SECTION';

-- 5-2. HUB_TECH(기술연구소) : 공급망 인벤토리/승인 관리/권한 관리 제외
INSERT INTO Z_HUB_MENU_AUTH_HSPF (COMP_ID, ROLE_CD, MENU_ID, READ_YN, WRITE_YN, APPR_YN, USE_YN, INSRT_USR_ID, UPDT_USR_ID)
SELECT COMP_ID, 'HUB_TECH', MENU_ID, 'Y', 'Y', 'N', 'Y', 'SYSTEM', 'SYSTEM'
  FROM Z_HUB_MENU_HSPF
 WHERE COMP_ID = 'HSN'
   AND MENU_ID IN ('HUB_WORKPLACE', 'HUB_DASHBOARD', 'HUB_WORKFLOW', 'HUB_PRODUCT',
                   'HUB_SOURCING', 'HUB_CHAT', 'HUB_CALENDAR', 'HUB_SURVEY');

-- 5-3. SU(공급사) : 워크플로우/승인 관리/일정 관리/권한 관리 제외, 조회 위주
INSERT INTO Z_HUB_MENU_AUTH_HSPF (COMP_ID, ROLE_CD, MENU_ID, READ_YN, WRITE_YN, APPR_YN, USE_YN, INSRT_USR_ID, UPDT_USR_ID)
SELECT COMP_ID, 'SU', MENU_ID, 'Y', 'N', 'N', 'Y', 'SYSTEM', 'SYSTEM'
  FROM Z_HUB_MENU_HSPF
 WHERE COMP_ID = 'HSN'
   AND MENU_ID IN ('HUB_WORKPLACE', 'HUB_DASHBOARD', 'HUB_PRODUCT',
                   'HUB_SOURCING', 'HUB_SUPPLIER', 'HUB_CHAT', 'HUB_SURVEY');

-- 공급사는 자사 제품 제안 등록이 필요하므로 해당 메뉴만 등록 권한 부여
UPDATE Z_HUB_MENU_AUTH_HSPF
   SET WRITE_YN = 'Y', UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
 WHERE COMP_ID = 'HSN' AND ROLE_CD = 'SU' AND MENU_ID IN ('HUB_PRODUCT', 'HUB_SUPPLIER');

COMMIT;


--------------------------------------------------------------------------------
-- 6. 화면 구축 시 READY_YN 전환
--    이미 4번 시드를 적용한 환경에서 화면을 새로 붙였을 때 실행.
--------------------------------------------------------------------------------
-- UPDATE Z_HUB_MENU_HSPF
--    SET READY_YN = 'Y', UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN'
--    AND MENU_ID IN ('HUB_WORKFLOW', 'HUB_SOURCING', 'HUB_APPROVAL', 'HUB_PRODUCT');
-- COMMIT;


--------------------------------------------------------------------------------
-- 7. 확인용 조회
--------------------------------------------------------------------------------
-- 전체 메뉴 트리
-- SELECT LPAD(' ', (MENU_LVL - 1) * 4) || MENU_NM AS MENU_TREE,
--        MENU_ID, MENU_TYPE, MENU_URL, ICON_CLS, BADGE_KEY, READY_YN
--   FROM Z_HUB_MENU_HSPF
--  WHERE COMP_ID = 'HSN' AND USE_YN = 'Y'
--  START WITH UP_MENU_ID IS NULL
--  CONNECT BY PRIOR MENU_ID = UP_MENU_ID
--  ORDER SIBLINGS BY SORT_SEQ;

-- 롤별 노출 메뉴 수
-- SELECT ROLE_CD, COUNT(*) FROM Z_HUB_MENU_AUTH_HSPF
--  WHERE COMP_ID = 'HSN' AND USE_YN = 'Y' AND READ_YN = 'Y'
--  GROUP BY ROLE_CD;


--------------------------------------------------------------------------------
-- 8. 롤백
--------------------------------------------------------------------------------
-- DROP TABLE Z_HUB_MENU_AUTH_HSPF;
-- DROP TABLE Z_HUB_MENU_HSPF;
-- DELETE FROM Z_ROLE_HSPF WHERE COMP_ID = 'HSN' AND ROLE_CD = 'HUB_TECH';
-- COMMIT;
