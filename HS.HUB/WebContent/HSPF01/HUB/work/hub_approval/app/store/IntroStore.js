/*
 * 특정 소싱건의 공급사 소개요청 현황
 *   소개요청 팝업 하단 그리드에서 사용한다.
 */
Ext.define('HUB_APPROVAL.store.IntroStore', {
    extend: 'Ext.data.Store',

    requires: [
        'Ext.data.proxy.Ajax',
        'Ext.data.reader.Json'
    ],

    constructor: function (cfg) {
        var me = this;
        cfg = cfg || {};
        me.callParent([Ext.apply({
            storeId: 'IntroStore',
            fields: [
                'SRC_NO', 'BP_CD', 'BP_NM', 'ORIGIN',
                'INTRO_STAT_CD', 'INTRO_STAT_NM', 'INTRO_STAT_CLS',
                'INTRO_DT', 'DUE_DT', 'RESP_DT', 'REMARK', 'VER_TOKEN',
                { name: 'PROP_CNT', type: 'int' }
            ],
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_APPROVAL.jsp',
                actionMethods: { read: 'POST' },
                extraParams: { V_TYPE: 'S_INTRO' },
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
