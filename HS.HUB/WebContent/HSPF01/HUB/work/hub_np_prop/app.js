/*
 * 신규 제품 제안 (공급사 신규품목 작성)
 *   메뉴 : Z_HUB_MENU_HSPF.MENU_ID = 'HUB_NP_PROP'
 *   서버 : sql/HUB_NP_PROP.jsp -> USP_HUB_NP_PROP_HSPF
 *
 *   소싱 요청(hub_sourcing)과 같은 구조다. 소싱은 기술팀이 시작하고,
 *   신규제품은 공급사가 시작해 구매팀 접수 -> 기술팀 승인으로 흘러간다.
 */

Ext.Loader.setConfig({
    paths: {
        'Hub': '/HSPF01/HUB/common/js'
    }
});

Ext.application({
    name: 'HUB_NP_PROP',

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
        Ext.create('HUB_NP_PROP.view.MyViewport');
    }
});
