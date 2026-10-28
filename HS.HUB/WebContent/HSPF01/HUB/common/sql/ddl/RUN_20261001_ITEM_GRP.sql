--------------------------------------------------------------------------------
-- 실행 시트 : 품목그룹 코드 전환  (2026-10-01)
--
--   운영(HSPLATFORM)에 그대로 붙여넣어 실행하는 스크립트다.
--   설명/검증/롤백은 원본에 있다. 여기에는 실행할 문장만 담는다.
--
--     원본 : 03_HUB_CODE_ITEM_GRP.sql   (2번 + 3번)
--            01_HUB_SOURCING_DDL.sql    (113줄 COMMENT ON COLUMN 한 줄)
--
--   [실행 범위 확인 - 2026-10-01 기준 운영 DB 조회 결과]
--     메뉴 사용안함 처리 (Z_HUB_MENU_TRIM.sql)  -> 이미 반영됨. 실행 불필요.
--                                                  USE_YN='Y' 가 HUB_WORK /
--                                                  HUB_PRODUCT / HUB_SOURCING /
--                                                  HUB_APPROVAL 4건으로 확인됨.
--     품목그룹 코드 전환                        -> 미반영. 아래 1,2번 실행 대상.
--     CAT_CD 컬럼 코멘트                        -> 미반영. 아래 3번 실행 대상.
--
--   [01_HUB_SOURCING_DDL.sql 을 통째로 다시 돌리지 말 것]
--     그 파일은 이미 적용된 최초 구축 스크립트다. CREATE TABLE 과
--     8-3 의 코드 시드(RAW/PART/EQUIP/CHEM/ETC INSERT)가 들어 있어
--     재실행하면 오류가 난다. 그 파일에서 지금 실행할 것은 3번 한 줄뿐이다.
--
--   [실행 순서] 1 -> 2 -> 3 -> COMMIT -> 4(검증)
--   [소요] 즉시. 톰캣 재기동 불필요. 콤보박스는 매번 서버에서 읽는다.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 기존 품목그룹 코드 내리기 (행은 남긴다)
--    기존 소싱요청이 이 값을 들고 있어서 지우면 그리드 품목그룹 칸이 빈칸이 된다.
--    USE_YN='N' 이면 콤보박스에서만 사라지고 이름 표시는 계속 된다.
--------------------------------------------------------------------------------
UPDATE HUB_CODE_HSPF
   SET USE_YN      = 'N',
       UPDT_USR_ID = 'SYSTEM',
       UPDT_DT     = SYSTIMESTAMP
 WHERE COMP_ID = 'HSN'
   AND MAST_CD = 'SRC_CAT'
   AND DTL_CD IN ('RAW', 'PART', 'EQUIP', 'CHEM', 'ETC')
   AND USE_YN  = 'Y';

-- 기대 : 5행


--------------------------------------------------------------------------------
-- 2. B_DTL_INFO(BI08) 의 TA~TH 를 품목그룹 코드로 적재
--    TA EPDM / TB 천연고무 / TC 합성고무 / TD 특수고무
--    TE 카본블랙 / TF 고무배합유 / TG 고무약품 / TH 자동차부품
--------------------------------------------------------------------------------
MERGE INTO HUB_CODE_HSPF T
USING ( SELECT 'HSN'              AS COMP_ID,
               'SRC_CAT'          AS MAST_CD,
               D.DTL_CD           AS DTL_CD,
               D.DTL_NM           AS DTL_NM,
               D.PRINT_SEQ * 10   AS SORT_SEQ
          FROM B_DTL_INFO D
         WHERE D.COMP_ID = 'HSN'
           AND D.MAST_CD = 'BI08'
           AND D.DTL_CD IN ('TA','TB','TC','TD','TE','TF','TG','TH') ) S
   ON ( T.COMP_ID = S.COMP_ID AND T.MAST_CD = S.MAST_CD AND T.DTL_CD = S.DTL_CD )
 WHEN MATCHED THEN
      UPDATE SET T.DTL_NM      = S.DTL_NM,
                 T.SORT_SEQ    = S.SORT_SEQ,
                 T.USE_YN      = 'Y',
                 T.UPDT_USR_ID = 'SYSTEM',
                 T.UPDT_DT     = SYSTIMESTAMP
 WHEN NOT MATCHED THEN
      INSERT (COMP_ID, MAST_CD, DTL_CD, DTL_NM, SORT_SEQ, USE_YN,
              INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
      VALUES (S.COMP_ID, S.MAST_CD, S.DTL_CD, S.DTL_NM, S.SORT_SEQ, 'Y',
              'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP);

-- 기대 : 8행


--------------------------------------------------------------------------------
-- 3. 컬럼 코멘트 갱신 (01_HUB_SOURCING_DDL.sql 113줄)
--    DDL 이라 Tibero 에서 자동 커밋된다. 데이터에는 영향이 없다.
--------------------------------------------------------------------------------
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.CAT_CD IS '품목그룹 (HUB_CODE_HSPF MAST_CD=SRC_CAT. 원천은 B_DTL_INFO MAST_CD=BI08)';


COMMIT;


--------------------------------------------------------------------------------
-- 4. 검증 (실행 후)
--------------------------------------------------------------------------------
-- 4-1. 콤보박스에 뜨는 목록. 8행 / TA~TH 가 나와야 한다.
SELECT DTL_CD, DTL_NM, SORT_SEQ
  FROM HUB_CODE_HSPF
 WHERE COMP_ID = 'HSN' AND MAST_CD = 'SRC_CAT' AND USE_YN = 'Y'
 ORDER BY SORT_SEQ, DTL_CD;

-- 4-2. 이름이 안 나오는 문서가 있는지. 0행이어야 한다.
SELECT A.SRC_NO, A.CAT_CD
  FROM HUB_SRC_REQ_HSPF A
       LEFT OUTER JOIN HUB_CODE_HSPF C
         ON C.COMP_ID = A.COMP_ID AND C.MAST_CD = 'SRC_CAT' AND C.DTL_CD = A.CAT_CD
 WHERE A.COMP_ID = 'HSN'
   AND A.CAT_CD IS NOT NULL
   AND C.DTL_CD IS NULL;


--------------------------------------------------------------------------------
-- 5. 실행하지 않는 것 (판단 필요)
--
--    기존 소싱요청 4건이 아직 구코드를 들고 있다.
--      SR26080001 CHEM / SR26080002 EQUIP / SR26080003 PART / SR26100001 PART
--    전부 제목이 '테스트...' 인 테스트 문서다.
--    구코드와 신코드가 1:1 로 대응되지 않아(설비/기계는 대응 코드 없음)
--    자동 변환하지 않았다. 1번 덕분에 이름은 계속 보이므로 당장 깨지는 화면은 없다.
--    정리하기로 하면 03_HUB_CODE_ITEM_GRP.sql 의 4-A / 4-B 를 참고한다.
--------------------------------------------------------------------------------
