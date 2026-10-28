/*
 * 신규 제품 제안 현황 상단 툴바 (조회 전용)
 *   타이틀 부제는 MyController.onLaunch 에서 롤에 맞게 바꾼다.
 */
Ext.define('HUB_NP_STATUS.view.TbButton', {
    extend: 'Ext.toolbar.Toolbar',
    alias: 'widget.toolbarBtn',

    requires: [
        'Ext.container.Container',
        'Ext.button.Button'
    ],

    cls: 'hub-toolbar',

    items: [
        {
            xtype: 'component',
            id: 'pageTitle',
            cls: 'hub-page-title',
            html: '신규 제품 제안 현황'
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
            id: 'detailBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            glyph: 'xf06e@FontAwesome',
            text: '상세'
        },
        {
            xtype: 'button',
            id: 'clrBtn',
            margin: '0 3 0 0',
            width: 80,
            glyph: 'xf011@FontAwesome',
            text: '초기화'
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
