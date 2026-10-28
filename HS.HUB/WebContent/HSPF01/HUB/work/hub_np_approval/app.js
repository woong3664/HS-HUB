/*
 * 신규제품 승인 관리 (구매팀 접수 / 기술팀 승인)
 *   메뉴 : Z_HUB_MENU_HSPF.MENU_ID = 'HUB_NP_APPROVAL'
 *   서버 : sql/HUB_NP_APPROVAL.jsp -> USP_HUB_NP_APPR_HSPF
 *
 *   소싱 승인 관리(hub_approval)와 같은 구조다. 다른 점은 판단이 2단계라는 것.
 *     구매팀(AD)       : 접수대기(SUB) 건을 접수 / 미접수
 *     기술팀(HUB_TECH) : 구매팀이 접수한(RCV) 건을 승인 / 미승인
 *   한 화면을 두 롤이 같이 쓰고, 롤에 따라 버튼 구성이 달라진다(MyController.onLaunch).
 */

Ext.Loader.setConfig({
    paths: {
        'Hub': '/HSPF01/HUB/common/js'
    }
});

Ext.application({
    name: 'HUB_NP_APPROVAL',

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
        Ext.create('HUB_NP_APPROVAL.view.MyViewport');
    }
});
