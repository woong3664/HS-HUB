/* 제품제안 모델 */
Ext.define('HUB_PRODUCT.model.MyModel', {
    extend: 'Ext.data.Model',

    idProperty: 'PROP_NO',

    fields: [
        { name: 'PROP_NO',      type: 'string' },
        { name: 'SRC_NO',       type: 'string' },
        { name: 'SRC_TITLE',    type: 'string' },
        { name: 'BP_CD',        type: 'string' },
        { name: 'BP_NM',        type: 'string' },
        { name: 'PROD_NM',      type: 'string' },
        { name: 'MAKER',        type: 'string' },
        { name: 'ORIGIN',       type: 'string' },
        { name: 'MODEL_NO',     type: 'string' },
        { name: 'UNIT_PRC',     type: 'number', allowNull: true },
        { name: 'CURR_CD',      type: 'string' },
        { name: 'MOQ',          type: 'number', allowNull: true },
        { name: 'UOM',          type: 'string' },
        { name: 'LEAD_TIME',    type: 'int',    allowNull: true },
        { name: 'PROP_DESC',    type: 'string' },
        { name: 'STAT_CD',      type: 'string' },
        { name: 'STAT_NM',      type: 'string' },
        { name: 'STAT_CLS',     type: 'string' },
        { name: 'SUB_DT',       type: 'string' },
        { name: 'EVAL_USR_ID',  type: 'string' },
        { name: 'EVAL_USR_NM',  type: 'string' },
        { name: 'EVAL_DT',      type: 'string' },
        { name: 'EVAL_COMMENT', type: 'string' },
        { name: 'INSRT_DT',     type: 'string' },
        { name: 'FILE_CNT',     type: 'int' },
        { name: 'MSDS_YN',      type: 'string' },
        { name: 'TDS_YN',       type: 'string' },
        { name: 'COA_YN',       type: 'string' },
        { name: 'EDITABLE_YN',  type: 'string' },
        { name: 'VER_TOKEN',    type: 'string' }
    ]
});
