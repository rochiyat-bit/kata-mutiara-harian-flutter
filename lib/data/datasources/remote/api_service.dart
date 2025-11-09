import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import '../../../core/constants/api_constants.dart';
import '../../models/quote_model.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
@lazySingleton
abstract class ApiService {
  @factoryMethod
  factory ApiService(Dio dio) = _ApiService;

  @GET(ApiConstants.dailyQuote)
  Future<QuoteModel> getDailyQuote();

  @GET(ApiConstants.quoteHistory)
  Future<List<QuoteModel>> getQuoteHistory(
    @Query('page') int page,
    @Query('limit') int limit,
    @Query('category') String? category,
  );

  @POST(ApiConstants.registerFCM)
  Future<void> registerFCMToken(
    @Body() Map<String, dynamic> data,
  );

  @POST(ApiConstants.incrementView)
  Future<void> incrementView(
    @Body() Map<String, dynamic> data,
  );

  @POST(ApiConstants.incrementShare)
  Future<void> incrementShare(
    @Body() Map<String, dynamic> data,
  );
}
