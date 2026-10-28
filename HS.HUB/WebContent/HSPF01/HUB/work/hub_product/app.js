/*
 * 제품 소개 및 제안
 *   메뉴 : Z_HUB_MENU_HSPF.MENU_ID = 'HUB_PRODUCT'
 *   서버 : sql/HUB_PRODUCT.jsp      -> USP_HUB_PROD_PROP_HSPF
 *          sql/HUB_PRODUCT_FILE.jsp -> USP_HUB_PROD_PROP_FILE_HSPF
 *
 *   한 화면을 공급사와 사내(구매팀/기술팀)가 같이 쓴다.
 *   롤에 따라 툴바 버튼 구성이 달라진다(MyController.onLaunch).
 */

Ext.Loader.setConfig({
    paths: {
        'Hub': '/HSPF01/HUB/common/js'
    }
});

Ext.application({
    name: 'HUB_PRODUCT',

    requires: [
        'Hub.Util'
    ],
    models: [
        'MyModel'
    ],
    stores: [
        'MyStore',
        'SrcStore',
        'FileStore'
    ],
    views: [
        'MyViewport',
        'TbButton',
        'MySearchForm',
        'MyGrid',
        'WinDetail',
        'WinEval'
    ],
    controllers: [
        'MyController',
        'TbButtonController',
        'MyGridController'
    ],

    launch: function () {
        Ext.create('HUB_PRODUCT.view.MyViewport');
    }
});
