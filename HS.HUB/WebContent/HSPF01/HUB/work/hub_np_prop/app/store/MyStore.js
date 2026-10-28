/*
 * 신규 제품 제안 조회 스토어
 *   읽기 전용이다. 쓰기는 액션 단위 POST(HubUtil.action)로 처리한다.
 *   (사유는 hub_sourcing/app/store/MyStore.js 주석 참고)
 */
Ext.define('HUB_NP_PROP.store.MyStore', {
    extend: 'Ext.data.Store',

    requires: [
        'HUB_NP_PROP.model.MyModel',
        'Ext.data.proxy.Ajax',
        'Ext.data.reader.Json'
    ],

    constructor: function (cfg) {
        var me = this;
        cfg = cfg || {};
        me.callParent([Ext.apply({
            storeId: 'MyStore',
            model: 'HUB_NP_PROP.model.MyModel',
            autoLoad: false,
            remoteSort: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_NP_PROP.jsp',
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
