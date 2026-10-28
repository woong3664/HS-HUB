Ext.define('frame.store.MenuStore', {
	extend : 'Ext.data.TreeStore',
	storeId : 'MenuStore',
	model : 'frame.model.MenuModel',

})

	
// requires: [
// 'Ext.data.proxy.Ajax',
// 'Ext.data.reader.Json',
// 'frame.model.MenuModel',
// ],
// proxy: {
// type: 'ajax',
// reader: {
// type: 'json',
// rootProperty: 'root'
// }
// },
// root: {
// expanded: true,
// text: "My Root",
// children: [
// { text: "Child 1", leaf: true },
// { text: "Child 2", expanded: true, children: [
// { text: "GrandChild", leaf: true }
// ] }
// ]
// }

