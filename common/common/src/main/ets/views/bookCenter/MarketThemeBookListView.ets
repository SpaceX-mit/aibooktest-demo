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

  //获取绘本列表
  async getBookList(page: number) {
    bookService.requestThemeBookList(this.themeId, page, this.pageSize)
      .then(async (re: HTTP.CustomResponse<MODELS.BookMarketListResponse>) => {
        // logger.info('zfy get market theme BookList success：' + re.data?.books.length);
        if (!re.data) {
          this.showResult = true
          return
        }
        if (re.data.books.length === 0) {
          //没有更多数据
          this.showResult = true
          this.noMoreData = true
          return
        }
        let pageList: BookInfoModelV1[] = []
        for (let index = 0; index < re.data.books.length; index++) {
          const element: BookMarketListItem = re.data?.books[index];
          let bookInfo: BookInfoModel = await bookResourceUtil.parseFromBookMarketListItem(element)
          let bookInfoV1:BookInfoModelV1 = bookResourceUtil.transformV2ToV1(bookInfo)
          pageList.push(bookInfoV1)
        }
        if (pageList.length > 0) {
          if (this.currentPage === 1) {
            this.bookList = []
          }
          this.bookList.push(...pageList)
          this.dataSource.pushDataSet(pageList)
        }
        this.currentPage++

        this.showResult = true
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
              console.log('zfy BookListScroll start')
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
                console.log('zfy BookListScroll send isScrolling false')
                emitter.emit(this.eventScrollState, { data: { isScrolling: false } });
              },100)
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