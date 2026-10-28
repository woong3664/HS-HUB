/*
 * 승인 관리 (관리자/구매팀)
 *   메뉴 : Z_HUB_MENU_HSPF.MENU_ID = 'HUB_APPROVAL'
 *   서버 : sql/HUB_APPROVAL.jsp -> USP_HUB_APPR_HSPF
 */

Ext.Loader.setConfig({
    paths: {
        'Hub': '/HSPF01/HUB/common/js'
    }
});

Ext.application({
    name: 'HUB_APPROVAL',

    requires: [
        'Hub.Util'
    ],
    models: [
        'MyModel'
    ],
    stores: [
        'MyStore',
        'IntroStore',
        'BpStore'
    ],
    views: [
        'MyViewport',
        'TbButton',
        'MySearchForm',
        'MyGrid',
        'WinDetail',
        'WinIntro'
    ],
    controllers: [
        'MyController',
        'TbButtonController',
        'MyGridController'
    ],

    launch: function () {
        Ext.create('HUB_APPROVAL.view.MyViewport');
    }
});
