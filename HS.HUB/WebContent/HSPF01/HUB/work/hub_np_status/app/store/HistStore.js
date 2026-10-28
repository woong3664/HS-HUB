/*
 * 특정 신규 제품 제안의 처리 이력
 *   상세 팝업 하단 그리드에서 사용한다. 공급사는 자사 건만 내려온다(프로시저에서 제한).
 */
Ext.define('HUB_NP_STATUS.store.HistStore', {
    extend: 'Ext.data.Store',

    requires: [
        'Ext.data.proxy.Ajax',
        'Ext.data.reader.Json'
    ],

    constructor: function (cfg) {
        var me = this;
        cfg = cfg || {};
        me.callParent([Ext.apply({
            storeId: 'HistStore',
            fields: [
                { name: 'SEQ', type: 'int' },
                'ACT_CD', 'ACT_NM', 'FR_STAT_NM', 'TO_STAT_NM', 'TO_STAT_CLS',
                'ACT_USR_NM', 'ACT_DT', 'ACT_COMMENT'
            ],
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_NP_STATUS.jsp',
                actionMethods: { read: 'POST' },
                extraParams: { V_TYPE: 'S_HIST' },
                timeout: 120000,
                reader: {
                    type: 'json',
                    rootProperty: 'resultList',
                    successProperty: 'success',
                    messageProperty: 'message'
                }
            }
        }, cfg)]);
    }
});
