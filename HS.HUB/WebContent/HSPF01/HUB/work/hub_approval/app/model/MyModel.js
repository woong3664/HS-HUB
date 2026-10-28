/*
 * 승인관리 목록 모델 (소싱요청 기준)
 */
Ext.define('HUB_APPROVAL.model.MyModel', {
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
        { name: 'REQ_USR_ID',   type: 'string' },
        { name: 'REQ_USR_NM',   type: 'string' },
        { name: 'REQ_DEPT_NM',  type: 'string' },
        { name: 'REQ_DT',       type: 'string' },
        { name: 'APPR_USR_ID',  type: 'string' },
        { name: 'APPR_USR_NM',  type: 'string' },
        { name: 'APPR_DT',      type: 'string' },
        { name: 'APPR_COMMENT', type: 'string' },
        { name: 'INTRO_DT',     type: 'string' },
        { name: 'WAIT_DAYS',    type: 'int' },
        { name: 'INTRO_CNT',    type: 'int' },
        { name: 'PROP_CNT',     type: 'int' },
        { name: 'VER_TOKEN',    type: 'string' }
    ]
});
