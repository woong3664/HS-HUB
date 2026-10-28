/*
 * 소싱 센터 (기술팀 소싱요청)
 *   메뉴 : Z_HUB_MENU_HSPF.MENU_ID = 'HUB_SOURCING'
 *   서버 : sql/HUB_SOURCING.jsp -> USP_HUB_SRC_REQ_HSPF
 */

Ext.Loader.setConfig({
    paths: {
        'Hub': '/HSPF01/HUB/common/js'
    }
});

Ext.application({
    name: 'HUB_SOURCING',

    requires: [
        'Hub.Util'
    ],
    models: [
        'MyModel'
    ],
    stores: [
        'MyStore'
    ],
    views: [
        'MyViewport',
        'TbButton',
        'MySearchForm',
        'MyGrid',
        'WinDetail'
    ],
    controllers: [
        'MyController',
        'TbButtonController',
        'MyGridController'
    ],

    launch: function () {
        Ext.create('HUB_SOURCING.view.MyViewport');
    }
});
