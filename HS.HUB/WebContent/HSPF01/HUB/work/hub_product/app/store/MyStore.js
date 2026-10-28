/* 제품제안 목록 (조회 전용) */
Ext.define('HUB_PRODUCT.store.MyStore', {
    extend: 'Ext.data.Store',

    requires: [
        'HUB_PRODUCT.model.MyModel',
        'Ext.data.proxy.Ajax',
        'Ext.data.reader.Json'
    ],

    constructor: function (cfg) {
        var me = this;
        cfg = cfg || {};
        me.callParent([Ext.apply({
            storeId: 'MyStore',
            model: 'HUB_PRODUCT.model.MyModel',
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_PRODUCT.jsp',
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
