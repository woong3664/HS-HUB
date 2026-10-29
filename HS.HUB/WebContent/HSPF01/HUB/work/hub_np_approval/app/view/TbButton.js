/*
 * 신규제품 승인 관리 상단 툴바
 *   구매팀 버튼(접수/미접수)과 기술팀 버튼(승인/미승인)이 함께 있고,
 *   MyController.onLaunch 에서 롤에 따라 감춘다.
 */
Ext.define('HUB_NP_APPROVAL.view.TbButton', {
    extend: 'Ext.toolbar.Toolbar',
    alias: 'widget.toolbarBtn',

    requires: [
        'Ext.container.Container',
        'Ext.toolbar.Spacer',
        'Ext.button.Button'
    ],

    cls: 'hub-toolbar',

    items: [
        {
            xtype: 'component',
            id: 'pageTitle',
            cls: 'hub-page-title',
            html: '승인 관리'
        },
        { xtype: 'container', flex: 1 },
        {
            xtype: 'button',
            id: 'selBtn',
            margin: '0 3 0 0',
            width: 80,
            glyph: 'xf002@FontAwesome',
            text: '조회'
        },
        {
            xtype: 'button',
            id: 'clrBtn',
            margin: '0 3 0 0',
            width: 95,
            glyph: 'xf011@FontAwesome',
            text: '초기화'
        },
        /* 조회 계열과 처리 계열 버튼 사이 간격 */
        { xtype: 'tbspacer', width: 20 },
        /* 상세는 행 더블클릭으로 연다. 버튼은 숨겨 둔다 */
        {
            xtype: 'button',
            id: 'detailBtn',
            hidden: true,
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            glyph: 'xf06e@FontAwesome',
            text: '상세'
        },
        /* ── 구매팀 : 접수 판단 ── */
        {
            xtype: 'button',
            id: 'rcvBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            cls: 'hub-btn-ok',
            glyph: 'xf00c@FontAwesome',
            text: '접수'
        },
        {
            xtype: 'button',
            id: 'retBtn',
            margin: '0 3 0 0',
            width: 95,
            disabled: true,
            cls: 'hub-btn-danger',
            glyph: 'xf00d@FontAwesome',
            text: '미접수'
        },
        /* ── 기술팀 : 승인 판단 ── */
        {
            xtype: 'button',
            id: 'aprBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            cls: 'hub-btn-ok',
            glyph: 'xf00c@FontAwesome',
            text: '승인'
        },
        {
            xtype: 'button',
            id: 'rejBtn',
            margin: '0 3 0 0',
            width: 95,
            disabled: true,
            cls: 'hub-btn-danger',
            glyph: 'xf00d@FontAwesome',
            text: '미승인'
        },
        {
            xtype: 'button',
            id: 'clsBtn',
            margin: '0 3 0 0',
            width: 80,
            glyph: 'xf00d@FontAwesome',
            text: '닫기'
        }
    ]
});
