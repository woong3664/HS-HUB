/* 신규제품 승인 관리 목록 (조회 전용) */
Ext.define('HUB_NP_APPROVAL.store.MyStore', {
    extend: 'Ext.data.Store',

    requires: [
        'HUB_NP_APPROVAL.model.MyModel',
        'Ext.data.proxy.Ajax',
        'Ext.data.reader.Json'
    ],

    constructor: function (cfg) {
        var me = this;
        cfg = cfg || {};
        me.callParent([Ext.apply({
            storeId: 'MyStore',
            model: 'HUB_NP_APPROVAL.model.MyModel',
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_NP_APPROVAL.jsp',
                actionMethods: { read: 'POST' },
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
