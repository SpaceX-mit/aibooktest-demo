import { BookListSubItemComp } from "common/src/main/ets/components/bookCenter/BookListSubItemComp";
import { BackBtuComp } from "common/src/main/ets/components/global/BackBtuComp";
import { FONT_NAME, FULL_SCREEN } from "common/src/main/ets/constants/UIConstant";
import { bookService } from "../../http";
import { EVENT_ID, NAV_PATH } from "../../enums";
import { BookInfoModel, BookInfoModelV1, BookMarketListItem } from "../../models";
import { HTTP, MODELS } from "common";
import { emitter } from "@kit.BasicServicesKit";
import { BookDownloadState } from "common/src/main/ets/models/BookInfo";
import { BookListDataSourceV1 } from "common/src/main/ets/dataSources/BookListDataSourceV1";
import { bookResourceUtil } from "../../utils/BookResourceUtil";

export interface MarketThemeBookListParams {
  themeId: number,
  themeTitle: string
}

/**
 * 绘本市场主题绘本列表页 V1
 */
@Entry
@Component
export struct MarketThemeBookListView {
  @StorageLink('navPathStack') navPathStack: NavPathStack = new NavPathStack();
  private themeId: number = 0
  private themeTitle: string = ''
  @State bookList: BookInfoModelV1[] = []
  @State dataSource: BookListDataSourceV1 = new BookListDataSourceV1()
  @State showThemeTag: string = ''
  private currentPage: number = 1
  private pageSize: number = 60
  private noMoreData: boolean = false
  @State showResult: boolean = false

  private eventScrollState: emitter.InnerEvent = { eventId: EVENT_ID.LIST_SCROLL_STATE_CHANGE, priority: emitter.EventPriority.IMMEDIATE };
  private isScrolling:boolean = false
  private scrollTimer:number = -1

  aboutToAppear(): void {
    if (this.navPathStack.getParamByName(NAV_PATH.MARKET_THEME_BOOK_LIST).length > 0) {
      let params = this.navPathStack.getParamByName(NAV_PATH.MARKET_THEME_BOOK_LIST)[0] as MarketThemeBookListParams
      this.themeId = params.themeId
      this.themeTitle = params.themeTitle
    }

    const eventBookDownload: emitter.InnerEvent = { eventId: EVENT_ID.BOOK_DOWNLOAD, priority: emitter.EventPriority.IMMEDIATE }
    emitter.on(eventBookDownload, this.bookDownloadEventCallback)

    const eventBookDownloadProcess: emitter.InnerEvent = { eventId: EVENT_ID.BOOK_DOWNLOAD_PROGRESS_CHANGE, priority: emitter.EventPriority.IMMEDIATE }
    emitter.on(eventBookDownloadProcess, this.bookDownloadProgressEventCallback)

    setTimeout(() => {
      this.loadData()
    }, 0)
  }

  async loadData(){
    this.getBookList(this.currentPage)
  }

  bookDownloadEventCallback = (data: emitter.EventData) => {
    if (data.data) {
      let book_id = data.data.book_id as string
      let findBookItem = this.bookList.find(item=>item.book_id === book_id);
      if (findBookItem){
        let success = data.data.success as boolean
        if (success) {
          //资源下载成功
          findBookItem.downloaded = BookDownloadState.DOWNLOADED
        } else {
          //资源下载失败
          findBookItem.downloaded = BookDownloadState.DOWNLOAD_FAIL
        }
      }
    }
  }

  bookDownloadProgressEventCallback = (data: emitter.EventData) => {
    if (data.data) {
      let book_id = data.data.book_id as string
      let findBookItem = this.bookList.find(item=>item.book_id === book_id);
      if (findBookItem){
        let progress = data.data.progress as number
        findBookItem.downloadProgress = progress
        // logger.info('zfy MarketThemeBookListView receive BOOK_DOWNLOAD_PROCESS_CHANGE：' + `${findBookItem.title}-downloadPorgress=${findBookItem.downloadProgress}`);
      }
    }
  }

  aboutToDisappear(): void {
    emitter.off(EVENT_ID.BOOK_DOWNLOAD, this.bookDownloadEventCallback)
    emitter.off(EVENT_ID.BOOK_DOWNLOAD_PROGRESS_CHANGE, this.bookDownloadProgressEventCallback)
  }

  //获取绘本列表 - 智能图片预加载策略
  async getBookList(page: number) {
    bookService.requestThemeBookList(this.themeId, page, this.pageSize)
      .then(async (re: HTTP.CustomResponse<MODELS.BookMarketListResponse>) => {
        console.info('MarketThemeBookListView: Starting to fetch book list for page:', page);
        
        if (!re.data) {
          console.info('MarketThemeBookListView: No data received')
          this.showResult = true
          return
        }
        
        if (re.data.books.length === 0) {
          console.info('MarketThemeBookListView: No more books available')
          this.showResult = true
          this.noMoreData = true
          return
        }
        
        let pageList: BookInfoModelV1[] = []
        
        // 第一步：快速处理数据，准备显示
        for (let index = 0; index < re.data.books.length; index++) {
          const element: BookMarketListItem = re.data.books[index];
          let bookInfo: BookInfoModel = await bookResourceUtil.parseFromBookMarketListItem(element)
          let bookInfoV1: BookInfoModelV1 = bookResourceUtil.transformV2ToV1(bookInfo)
          pageList.push(bookInfoV1)
        }
        
        console.info('MarketThemeBookListView: Data processing completed, books count:', pageList.length)
        
        if (pageList.length > 0) {
          // 优化：按行分批处理数据，每行3个绘本，避免一次性渲染过多组件
          if (this.currentPage === 1) {
            this.bookList = []
          }
          
          // 按行分组，每行3个绘本
          const booksPerRow = 3
          const rows: BookInfoModelV1[][] = []
          for (let i = 0; i < pageList.length; i += booksPerRow) {
            rows.push(pageList.slice(i, i + booksPerRow))
          }
          
          // 逐行添加数据，保持每行3个绘本的布局
          rows.forEach((row, rowIndex) => {
            setTimeout(() => {
              this.bookList.push(...row)
              this.dataSource.pushDataSet(row)
              console.info(`MarketThemeBookListView: Added row ${rowIndex + 1}, books: ${row.length}`)
              
              // 分批预加载图片，与数据添加同步进行
              this.preloadBookImages(row)
            }, rowIndex * 300) // 每行延迟300ms，确保平滑渲染
          })
          
          // 立即显示结果，让用户看到内容
          this.showResult = true
        }
        
        this.currentPage++
        console.info('MarketThemeBookListView: Book list fetch completed, current page:', this.currentPage)
      })
      .catch((error: Error) => {
        console.error('MarketThemeBookListView: Error fetching book list:', error.message)
        this.showResult = true
      })
  }
  
  // 后台预加载书籍图片 - 优化策略
  private async preloadBookImages(books: BookInfoModelV1[]): Promise<void> {
    console.info('MarketThemeBookListView: Starting background image preload for', books.length, 'books')
    
    // 分批预加载，避免一次性加载过多图片
    const batchSize = 3
    for (let i = 0; i < books.length; i += batchSize) {
      const batch = books.slice(i, i + batchSize)
      
      // 延迟预加载，给UI渲染留出时间
      setTimeout(() => {
        this.preloadImageBatch(batch, i)
      }, i * 300) // 每批延迟300ms
    }
  }
  
  // 预加载一批图片 - 使用事件通知机制
  private preloadImageBatch(books: BookInfoModelV1[], batchIndex: number): void {
    console.info(`MarketThemeBookListView: Preloading batch ${batchIndex / 3 + 1}, books: ${books.length}`)
    
    books.forEach((book) => {
      const imageUrl = bookResourceUtil.getBookShowCover(book)
      if (imageUrl) {
        // 使用事件机制通知子组件进行图片预加载
          setTimeout(() => {
            console.info(`MarketThemeBookListView: Notifying book ${book.book_id} to preload image`)
            // 发送事件通知特定书籍进行图片预加载
            const preloadEvent: emitter.InnerEvent = { eventId: 9999, priority: emitter.EventPriority.IMMEDIATE }
            emitter.emit(preloadEvent, { 
              data: { 
                book_id: book.book_id, 
                image_url: imageUrl,
                preload: true 
              } 
            })
          }, 100) // 小延迟，确保顺序加载
      }
    })
  }

  getKeyStr(list:BookInfoModelV1[]):string{
    let keyStr = ''
    for (let index = 0; index < list.length; index++) {
      const item = list[index];
      keyStr += item.book_id+item.downloaded+item.downloadProgress
    }
    return keyStr
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        if(this.showResult) {
          if ( this.bookList.length === 0) {
            Row() {
              Text($r('app.string.no_content'))
                .fontSize(80)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FF7B2E')
                .fontFamily(FONT_NAME)
                .textShadow({ radius: 5, color: 'rgba(79, 0, 0, 0.25)' })
            }
            .width(FULL_SCREEN)
            .height(FULL_SCREEN)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
          } else {
            List({ space: 20 }) {
              LazyForEach(this.dataSource, (item: BookInfoModelV1[], index: number) => {
                ListItem() {
                  BookListSubItemComp({ bookList: item, showThemeTag: this.themeTitle })
                    .margin({
                      top: index === 0 ? 110 : 0,
                      bottom: index === this.bookList.length - 1 ? 100 : 0
                    })
                }
              })
              // },(item: BookInfoModelV1[]) => item.length+"_"+this.getKeyStr(item))
            }
            // .flingSpeedLimit(500)
            .cachedCount(4)
            .width(FULL_SCREEN)
            .height(FULL_SCREEN)
            .listDirection(Axis.Vertical)
            .onReachEnd(() => {
              if (this.noMoreData) {
                // logger.info('zfy', 'no more data')
              } else {
                this.getBookList(this.currentPage)
              }
            })
            .onScrollStart(()=>{
              console.log('MarketThemeBookListView: Scroll started')
              clearTimeout(this.scrollTimer)
              this.isScrolling = true
              emitter.emit(this.eventScrollState, { data: { isScrolling: true } });
            })
            .onScrollStop(()=>{
              this.isScrolling = false
              this.scrollTimer = setTimeout(()=>{
                if (this.isScrolling) {
                  return
                }
                console.log('MarketThemeBookListView: Scroll stopped, triggering image load')
                emitter.emit(this.eventScrollState, { data: { isScrolling: false } });
                
                // 延迟触发图片加载，确保滚动完全停止
                if (this.showResult && this.bookList.length > 0) {
                  setTimeout(() => {
                    console.info('MarketThemeBookListView: Triggering image load after scroll stop')
                    // 强制触发子组件重新渲染，开始图片加载
                    this.bookList = [...this.bookList]
                  }, 800) // 增加到800ms延迟，确保滚动完全停止
                }
              }, 300) // 增加到300ms，减少频繁触发
            })
            // .flingSpeedLimit(500)
            .cachedCount(4)
          }
        }

        Row({ space: 10 }) {
          BackBtuComp()
        }
        .alignItems(VerticalAlign.Top)
        .height(110)
      }
      .width(FULL_SCREEN)
      .height(FULL_SCREEN)
      .backgroundImage($r('app.media.book_center_bg'))
      .backgroundImageSize(ImageSize.FILL)
      .backgroundColor('#004A3D')
    }
    .title("BookListSubView")
    .hideTitleBar(true)
  }
}