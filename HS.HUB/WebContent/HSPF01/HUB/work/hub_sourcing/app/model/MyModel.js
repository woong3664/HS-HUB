/*
 * 소싱요청 모델
 *   서버는 모든 값을 문자열로 내려준다(hubRsToJson). 숫자/날짜만 형변환한다.
 */
Ext.define('HUB_SOURCING.model.MyModel', {
    extend: 'Ext.data.Model',

    idProperty: 'SRC_NO',

    fields: [
        { name: 'SRC_NO',       type: 'string' },
        { name: 'TITLE',        type: 'string' },
        { name: 'CAT_CD',       type: 'string' },
        { name: 'CAT_NM',       type: 'string' },
        { name: 'ITEM_CD',      type: 'string' },
        { name: 'ITEM_NM',      type: 'string' },
        { name: 'REQ_QTY',      type: 'number', allowNull: true },
        { name: 'UOM',          type: 'string' },
        { name: 'NEED_DT',      type: 'string' },
        { name: 'SPEC_DESC',    type: 'string' },
        { name: 'REMARK',       type: 'string' },
        { name: 'STAT_CD',      type: 'string' },
        { name: 'STAT_NM',      type: 'string' },
        { name: 'STAT_CLS',     type: 'string' },
        { name: 'REQ_DEPT_CD',  type: 'string' },
        { name: 'REQ_DEPT_NM',  type: 'string' },
        { name: 'REQ_USR_ID',   type: 'string' },
        { name: 'REQ_USR_NM',   type: 'string' },
        { name: 'REQ_DT',       type: 'string' },
        { name: 'APPR_USR_ID',  type: 'string' },
        { name: 'APPR_USR_NM',  type: 'string' },
        { name: 'APPR_DT',      type: 'string' },
        { name: 'APPR_COMMENT', type: 'string' },
        { name: 'INTRO_DT',     type: 'string' },
        { name: 'INSRT_DT',     type: 'string' },
        { name: 'INTRO_CNT',    type: 'int' },
        { name: 'PROP_CNT',     type: 'int' },
        { name: 'EDITABLE_YN',  type: 'string' },
        /* 낙관적 락 토큰. 수정/액션 시 그대로 되돌려 보낸다. */
        { name: 'VER_TOKEN',    type: 'string' }
    ]
});
