/*
 * 신규 제품 제안 현황 (공급사 / 구매팀 / 기술팀 공용, 조회 전용)
 *   메뉴 : Z_HUB_MENU_HSPF.MENU_ID = 'HUB_NP_STATUS'
 *   서버 : sql/HUB_NP_STATUS.jsp -> USP_HUB_NP_PROP_HSPF (S_STAT / S_HIST)
 *
 *   구매팀 접수 여부와 기술팀 승인 여부를 공급사·구매팀이 모두 볼 수 있어야 한다.
 *   한 화면을 세 롤이 같이 쓰고, 보이는 범위는 프로시저가 롤로 거른다.
 *     공급사 : 자사 제안만     사내 : 전체 (작성중은 누구에게도 안 보인다)
 */

Ext.Loader.setConfig({
    paths: {
        'Hub': '/HSPF01/HUB/common/js'
    }
});

Ext.application({
    name: 'HUB_NP_STATUS',

    requires: [
        'Hub.Util'
    ],
    models: [
        'MyModel'
    ],
    stores: [
        'MyStore',
        'HistStore'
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
        Ext.create('HUB_NP_STATUS.view.MyViewport');
    }
});
