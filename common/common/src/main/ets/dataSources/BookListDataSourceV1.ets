import { BookInfoModelV1 } from "../models";

/**
 * 绘本列表DataSource（V1组件使用）
 */
export class BookListDataSourceV1 implements IDataSource {
  private ITEM_COUNT = 3
  private elements: BookInfoModelV1[][] = [];
  private listeners: DataChangeListener[] = [];

  totalCount(): number {
    return this.elements.length
  }

  getData(index: number): BookInfoModelV1[] {
    return this.elements[index]
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener);
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos: number = this.listeners.indexOf(listener);
    if (pos > 0) {
      this.listeners.splice(pos, 1);
    }
  }

  // 通知LazyForEach组件需要重载所有子组件
  notifyDataReload(): void {
    this.listeners.forEach(listener => {
      listener.onDataReloaded();
    });
  }

  // 通知LazyForEach组件需要在index对应索引处添加子组件
  notifyDataAdd(index: number): void {
    this.listeners.forEach(listener => {
      listener.onDatasetChange([{ type: DataOperationType.ADD, index: index }]);
    });
  }

  // 通知LazyForEach组件需要在index对应索引处批量添加子组件
  notifyDataAddSet(index: number, count: number): void {
    this.listeners.forEach(listener => {
      listener.onDatasetChange([{ type: DataOperationType.ADD, index: index, count: count }]);
    });
  }

  // 通知LazyForEach组件需要在index对应索引处更新子组件
  notifyDataChange(index: number): void {
    this.listeners.forEach(listener => {
      listener.onDatasetChange([{ type: DataOperationType.CHANGE, index: index }]);
    });
  }

  // 通知LazyForEach组件需要在index对应索引处更新子组件
  notifyDataItemChange(bookInfo: BookInfoModelV1): void {
    for (let i=0;i<this.elements.length;i++){
      let findItem = this.elements[i].find(item=>item.book_id===bookInfo.book_id)
      if (findItem) {
        this.notifyDataChange(i)
        break
      }
    }
  }

  // 通知LazyForEach组件需要在index对应索引处删除该子组件
  notifyDataDelete(index: number): void {
    this.listeners.forEach(listener => {
      listener.onDatasetChange([{ type: DataOperationType.DELETE, index: index }]);
    });
  }

  // 从结尾插入数据
  pushData(data: BookInfoModelV1): void {
    //判断结尾数组是否不满
    let lastIndex = this.elements.length - 1
    let leftNum = 0
    if (this.elements.length > 1) {
      leftNum = this.elements[lastIndex].length % this.ITEM_COUNT
    }
    if (leftNum > 0) {
      this.elements[lastIndex].push(data)
      this.notifyDataChange(lastIndex)
    } else {
      let newDataList: BookInfoModelV1[] = [data]
      this.elements.push(newDataList)
      this.notifyDataAdd(this.elements.length - 1);
    }
  }

  // 从结尾批量插入数据
  pushDataSet(dataSet: BookInfoModelV1[]): void {
    //判断结尾数组是否不满
    let lastIndex = this.elements.length - 1
    let leftNum = 0
    if (this.elements.length > 1) {
      leftNum = this.elements[lastIndex].length % this.ITEM_COUNT
    }
    if (leftNum > 0) {
      let needCount = this.ITEM_COUNT - leftNum
      let preList: BookInfoModelV1[] = []
      preList.push(...dataSet.slice(0, needCount))
      this.elements.push(preList)
      this.notifyDataChange(lastIndex);
      //判断是否还有剩余
      if (dataSet.length > needCount) {
        let leftList: BookInfoModelV1[][] = this.getGroupedItems(dataSet.slice(needCount - 1), this.ITEM_COUNT)
        this.elements.push(...leftList)
        this.notifyDataAddSet(lastIndex, leftList.length)
      }
    } else {

      let leftList: BookInfoModelV1[][] = this.getGroupedItems(dataSet, this.ITEM_COUNT)
      this.elements.push(...leftList)
      this.notifyDataAddSet(lastIndex+1, leftList.length)
    }
  }

  // 把 items 按每分组个数进行分组
  private getGroupedItems(bookItems: BookInfoModelV1[], spiltCount: number): BookInfoModelV1[][] {
    const result: BookInfoModelV1[][] = []
    for (let i = 0; i < bookItems.length; i += spiltCount) {
      result.push(bookItems.slice(i, i + spiltCount))
    }
    return result
  }

  //设置新数据
  setNewData(dataSet: BookInfoModelV1[]) {
    let groupList: BookInfoModelV1[][] = this.getGroupedItems(dataSet, this.ITEM_COUNT)
    this.elements = groupList
    // logger.info('zfy', 'setNewData elements length:' + this.elements.length)
    for (let index = 0; index < this.elements.length; index++) {
      this.notifyDataChange(index)
    }
  }
}