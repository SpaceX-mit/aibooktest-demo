import { BookDownloadState, BookInfoModel } from '../models/BookInfo'
import {
  BookInfoModelV1, BookMarketListItem,
   } from '../models';
import { JSON } from '@kit.ArkTS';


/**
 * 管理绘本下载的资源，包括图片、mp3、mp4等
 */
export class BookResourceUtil {
  //获取所有已下载的本地绘本
  async getAllLocalBooks(): Promise<BookInfoModel[]> {
    return []
  }


  transformV2ToV1(bookInfo: BookInfoModel): BookInfoModelV1 {
    let bookInfoV1: BookInfoModelV1 = new BookInfoModelV1()
    bookInfoV1.book_id = bookInfo.book_id
    bookInfoV1.title = bookInfo.title
    bookInfoV1.status = bookInfo.status
    bookInfoV1.story = bookInfo.story
    bookInfoV1.create_time = bookInfo.create_time
    bookInfoV1.update_time = bookInfo.update_time

    bookInfoV1.themes = bookInfo.themes
    bookInfoV1.themesKeys = bookInfo.themesKeys

    bookInfoV1.country = bookInfo.country
    bookInfoV1.lang = bookInfo.lang
    bookInfoV1.cover = bookInfo.cover
    bookInfoV1.age_range = bookInfo.age_range
    bookInfoV1.type = bookInfo.type
    bookInfoV1.isExactMatch = bookInfo.isExactMatch

    bookInfoV1.background_music = bookInfo.background_music
    bookInfoV1.characters = bookInfo.characters
    bookInfoV1.scenes = bookInfo.scenes
    bookInfoV1.questions = bookInfo.questions
    bookInfoV1.idempotency_key = bookInfo.idempotency_key

    bookInfoV1.downloaded = bookInfo.downloaded
    bookInfoV1.downloadedTime = bookInfo.downloadedTime
    bookInfoV1.generateProgress = bookInfo.generateProgress
    bookInfoV1.downloadProgress = bookInfo.downloadProgress
    bookInfoV1.downloadNum = bookInfo.downloadNum
    bookInfoV1.readCount = bookInfo.readCount
    bookInfoV1.isSelected = bookInfo.isSelected
    bookInfoV1.bookDownloadCount = bookInfo.bookDownloadCount

    bookInfoV1.isPreset = bookInfo.isPreset

    bookInfoV1.summary = bookInfo.summary
    bookInfoV1.moral = bookInfo.moral
    bookInfoV1.keywords = bookInfo.keywords
    bookInfoV1.emotions = bookInfo.emotions
    return bookInfoV1
  }


  //数据绘本市场接口返回类型转换
  async parseFromBookMarketListItem(bookListItem: BookMarketListItem): Promise<BookInfoModel> {
    // logger.info('zfy','parseFromBookMarketListItem:'+JSON.stringify(bookListItem))
    let model: BookInfoModel = new BookInfoModel()

    let localItem = (await this.getAllLocalBooks()).find(item => item.book_id === bookListItem.bookId)
    let useLocalItem = false
    if (localItem) {
      localItem.status = bookListItem.status
      if (localItem.downloaded === BookDownloadState.DOWNLOADED ||
        localItem.downloaded === BookDownloadState.DOWNLOADING ||
        localItem.downloaded === BookDownloadState.DOWNLOAD_FAIL) {
        // 已下载/正在下载绘本使用本地数据
        model = localItem
        model.bookDownloadCount = bookListItem.downloads
        useLocalItem = true
      } else {
        model.downloaded = BookDownloadState.NO_DOWNLOAD
        model.status = bookListItem.status
        model.scenes = localItem.scenes
        model.cover = localItem.cover
      }
    } else {
      model.status = bookListItem.status
    }
    if (!useLocalItem) {
      model.book_id = bookListItem.bookId
      model.title = bookListItem.title
      model.story = bookListItem.description
      model.cover = bookListItem.cover
      model.type = bookListItem.type
      model.isExactMatch = bookListItem.isExactMatch
      // model.create_time = bookListItem.create_time
      // model.update_time = bookListItem.update_time
      model.themes = JSON.stringify(bookListItem.themes)
      model.themesKeys = bookListItem.themes
      model.bookDownloadCount = bookListItem.downloads
    }

    // logger.info('zfy','transformed model:'+JSON.stringify(model))
    return model
  }

  /**
   * 获取可展示的封面资源路径
   */
  getBookShowCover(bookInfo: BookInfoModelV1): ResourceStr {
    try {
      if (bookInfo.cover && bookInfo.cover.length > 0) {
        return bookInfo.cover
      } else {
        return $r('app.media.icon_default_book_cover')
      }
    } catch (e) {
      return $r('app.media.icon_default_book_cover')
    }
  }
}

export const bookResourceUtil: BookResourceUtil = new BookResourceUtil();
