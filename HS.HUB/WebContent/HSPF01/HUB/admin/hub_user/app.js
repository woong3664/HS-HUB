/*
 * 사용자 관리 (구매팀 전용)
 *   메뉴 : Z_HUB_MENU_HSPF.MENU_ID = 'HUB_USER'  (관리 > 사용자 관리)
 *   서버 : sql/HUB_USER.jsp
 *
 *   권한 그룹 : 구매(AD 또는 사용중인 00000/7101) / 기술(HUB_TECH) / 공급사(SU)
 *   할 수 있는 일
 *     조회           권한 / 사용여부 / 검색어
 *     계정 추가      기술팀(BP 00007 고정) / 공급사(거래처 선택)만
 *     정보 수정      아이디/권한/부서 제외. 거래처는 공급사 계정만
 *     비밀번호 초기화 초기 비밀번호 1234 로 되돌린다
 */

Ext.Loader.setConfig({
    paths: {
        'Hub': '/HSPF01/HUB/common/js'
    }
});

Ext.application({
    name: 'HUB_USER',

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
        'WinUser',
        'WinBp'
    ],
    controllers: [
        'MyController',
        'TbButtonController',
        'MyGridController'
    ],

    launch: function () {
        Ext.create('HUB_USER.view.MyViewport');
    }
});
