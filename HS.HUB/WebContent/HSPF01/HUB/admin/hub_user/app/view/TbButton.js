/*
 * 사용자 관리 상단 툴바
 */
Ext.define('HUB_USER.view.TbButton', {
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
            html: '사용자 관리<span class="hub-sub">구매 / 기술 / 공급사 계정 조회, 추가, 수정, 비밀번호 초기화</span>'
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
        {
            xtype: 'button',
            id: 'resetPwBtn',
            margin: '0 3 0 0',
            width: 160,
            disabled: true,
            cls: 'hub-btn-danger',
            glyph: 'xf084@FontAwesome',
            text: '비밀번호 초기화'
        },
        {
            xtype: 'button',
            id: 'addBtn',
            margin: '0 3 0 0',
            width: 110,
            cls: 'hub-btn-primary',
            glyph: 'xf234@FontAwesome',
            text: '계정추가'
        },
        {
            /* 수정은 행 더블클릭으로 연다. 버튼은 숨겨 둔다 */
            xtype: 'button',
            id: 'editBtn',
            margin: '0 3 0 0',
            width: 80,
            hidden: true,
            disabled: true,
            glyph: 'xf044@FontAwesome',
            text: '수정'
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
