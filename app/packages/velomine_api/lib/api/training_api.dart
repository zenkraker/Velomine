//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;


class TrainingApi {
  TrainingApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'POST /api/v1/training/events' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [EventRequest] eventRequest (required):
  Future<Response> addEventWithHttpInfo(EventRequest eventRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/events';

    // ignore: prefer_final_locals
    Object? postBody = eventRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [EventRequest] eventRequest (required):
  Future<EventResponse?> addEvent(EventRequest eventRequest, { Future<void>? abortTrigger, }) async {
    final response = await addEventWithHttpInfo(eventRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'EventResponse',) as EventResponse;
    
    }
    return null;
  }

  /// A 409 carries the code goal_kind_taken in its problem details: the rider already has a goal of that kind, and at most three exist.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [AddLongTermGoalRequest] addLongTermGoalRequest (required):
  Future<Response> addLongTermGoalWithHttpInfo(AddLongTermGoalRequest addLongTermGoalRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/long-term-goals';

    // ignore: prefer_final_locals
    Object? postBody = addLongTermGoalRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// A 409 carries the code goal_kind_taken in its problem details: the rider already has a goal of that kind, and at most three exist.
  ///
  /// Parameters:
  ///
  /// * [AddLongTermGoalRequest] addLongTermGoalRequest (required):
  Future<LongTermGoalResponse?> addLongTermGoal(AddLongTermGoalRequest addLongTermGoalRequest, { Future<void>? abortTrigger, }) async {
    final response = await addLongTermGoalWithHttpInfo(addLongTermGoalRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'LongTermGoalResponse',) as LongTermGoalResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'DELETE /api/v1/training/sessions/{id}/easy' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<Response> backToTrainingPlanWithHttpInfo(String id, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/sessions/{id}/easy'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  Future<TrainingWeeksResponse?> backToTrainingPlan(String id, { Future<void>? abortTrigger, }) async {
    final response = await backToTrainingPlanWithHttpInfo(id, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TrainingWeeksResponse',) as TrainingWeeksResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'PUT /api/v1/training/long-term-goals/{id}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [ChangeLongTermGoalRequest] changeLongTermGoalRequest (required):
  Future<Response> changeLongTermGoalWithHttpInfo(String id, ChangeLongTermGoalRequest changeLongTermGoalRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/long-term-goals/{id}'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = changeLongTermGoalRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [ChangeLongTermGoalRequest] changeLongTermGoalRequest (required):
  Future<LongTermGoalResponse?> changeLongTermGoal(String id, ChangeLongTermGoalRequest changeLongTermGoalRequest, { Future<void>? abortTrigger, }) async {
    final response = await changeLongTermGoalWithHttpInfo(id, changeLongTermGoalRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'LongTermGoalResponse',) as LongTermGoalResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'DELETE /api/v1/training/events/{id}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<Response> deleteEventWithHttpInfo(String id, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/events/{id}'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  Future<void> deleteEvent(String id, { Future<void>? abortTrigger, }) async {
    final response = await deleteEventWithHttpInfo(id, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Performs an HTTP 'GET /api/v1/training/plan' operation and returns the [Response].
  Future<Response> getTrainingPlanWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/plan';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  Future<TrainingPlanResponse?> getTrainingPlan({ Future<void>? abortTrigger, }) async {
    final response = await getTrainingPlanWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TrainingPlanResponse',) as TrainingPlanResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /api/v1/training/week' operation and returns the [Response].
  Future<Response> getTrainingWeekWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/week';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  Future<TrainingWeeksResponse?> getTrainingWeek({ Future<void>? abortTrigger, }) async {
    final response = await getTrainingWeekWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TrainingWeeksResponse',) as TrainingWeeksResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /api/v1/training/events' operation and returns the [Response].
  Future<Response> listEventsWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/events';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  Future<ListEventsResponse?> listEvents({ Future<void>? abortTrigger, }) async {
    final response = await listEventsWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ListEventsResponse',) as ListEventsResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /api/v1/training/long-term-goals' operation and returns the [Response].
  Future<Response> listLongTermGoalsWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/long-term-goals';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  Future<ListLongTermGoalsResponse?> listLongTermGoals({ Future<void>? abortTrigger, }) async {
    final response = await listLongTermGoalsWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ListLongTermGoalsResponse',) as ListLongTermGoalsResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /api/v1/training/sessions/{id}/easy' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<Response> makeSessionEasyWithHttpInfo(String id, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/sessions/{id}/easy'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  Future<TrainingWeeksResponse?> makeSessionEasy(String id, { Future<void>? abortTrigger, }) async {
    final response = await makeSessionEasyWithHttpInfo(id, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TrainingWeeksResponse',) as TrainingWeeksResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /api/v1/training/sessions/{id}/match' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [MatchTrainingSessionRequest] matchTrainingSessionRequest (required):
  Future<Response> matchTrainingSessionWithHttpInfo(String id, MatchTrainingSessionRequest matchTrainingSessionRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/sessions/{id}/match'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = matchTrainingSessionRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [MatchTrainingSessionRequest] matchTrainingSessionRequest (required):
  Future<void> matchTrainingSession(String id, MatchTrainingSessionRequest matchTrainingSessionRequest, { Future<void>? abortTrigger, }) async {
    final response = await matchTrainingSessionWithHttpInfo(id, matchTrainingSessionRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Performs an HTTP 'POST /api/v1/training/sessions/{id}/move' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [MoveTrainingSessionRequest] moveTrainingSessionRequest (required):
  Future<Response> moveTrainingSessionWithHttpInfo(String id, MoveTrainingSessionRequest moveTrainingSessionRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/sessions/{id}/move'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = moveTrainingSessionRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [MoveTrainingSessionRequest] moveTrainingSessionRequest (required):
  Future<TrainingWeeksResponse?> moveTrainingSession(String id, MoveTrainingSessionRequest moveTrainingSessionRequest, { Future<void>? abortTrigger, }) async {
    final response = await moveTrainingSessionWithHttpInfo(id, moveTrainingSessionRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TrainingWeeksResponse',) as TrainingWeeksResponse;
    
    }
    return null;
  }

  /// Chips hold the goals the sentence names; a chip with a goalId changes that goal's target. Conflicts is faster_less_time when the sentence holds both sides.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [GoalSentenceRequest] goalSentenceRequest (required):
  Future<Response> readGoalSentenceWithHttpInfo(GoalSentenceRequest goalSentenceRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/long-term-goals/read';

    // ignore: prefer_final_locals
    Object? postBody = goalSentenceRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Chips hold the goals the sentence names; a chip with a goalId changes that goal's target. Conflicts is faster_less_time when the sentence holds both sides.
  ///
  /// Parameters:
  ///
  /// * [GoalSentenceRequest] goalSentenceRequest (required):
  Future<GoalSentenceResponse?> readGoalSentence(GoalSentenceRequest goalSentenceRequest, { Future<void>? abortTrigger, }) async {
    final response = await readGoalSentenceWithHttpInfo(goalSentenceRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GoalSentenceResponse',) as GoalSentenceResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'DELETE /api/v1/training/long-term-goals/{id}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<Response> removeLongTermGoalWithHttpInfo(String id, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/long-term-goals/{id}'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  Future<void> removeLongTermGoal(String id, { Future<void>? abortTrigger, }) async {
    final response = await removeLongTermGoalWithHttpInfo(id, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Performs an HTTP 'PUT /api/v1/training/plan' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [SaveTrainingPlanRequest] saveTrainingPlanRequest (required):
  Future<Response> saveTrainingPlanWithHttpInfo(SaveTrainingPlanRequest saveTrainingPlanRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/plan';

    // ignore: prefer_final_locals
    Object? postBody = saveTrainingPlanRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [SaveTrainingPlanRequest] saveTrainingPlanRequest (required):
  Future<TrainingPlanResponse?> saveTrainingPlan(SaveTrainingPlanRequest saveTrainingPlanRequest, { Future<void>? abortTrigger, }) async {
    final response = await saveTrainingPlanWithHttpInfo(saveTrainingPlanRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TrainingPlanResponse',) as TrainingPlanResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'PUT /api/v1/training/events/{id}/ride' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [SetEventRideRequest] setEventRideRequest (required):
  Future<Response> setEventRideWithHttpInfo(String id, SetEventRideRequest setEventRideRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/events/{id}/ride'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = setEventRideRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [SetEventRideRequest] setEventRideRequest (required):
  Future<EventResponse?> setEventRide(String id, SetEventRideRequest setEventRideRequest, { Future<void>? abortTrigger, }) async {
    final response = await setEventRideWithHttpInfo(id, setEventRideRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'EventResponse',) as EventResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /api/v1/training/sessions/{id}/skip' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [SkipTrainingSessionRequest] skipTrainingSessionRequest (required):
  Future<Response> skipTrainingSessionWithHttpInfo(String id, SkipTrainingSessionRequest skipTrainingSessionRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/sessions/{id}/skip'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = skipTrainingSessionRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [SkipTrainingSessionRequest] skipTrainingSessionRequest (required):
  Future<TrainingWeeksResponse?> skipTrainingSession(String id, SkipTrainingSessionRequest skipTrainingSessionRequest, { Future<void>? abortTrigger, }) async {
    final response = await skipTrainingSessionWithHttpInfo(id, skipTrainingSessionRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TrainingWeeksResponse',) as TrainingWeeksResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'DELETE /api/v1/training/plan' operation and returns the [Response].
  Future<Response> turnOffTrainingPlanWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/plan';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  Future<TrainingPlanResponse?> turnOffTrainingPlan({ Future<void>? abortTrigger, }) async {
    final response = await turnOffTrainingPlanWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TrainingPlanResponse',) as TrainingPlanResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'PUT /api/v1/training/events/{id}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [UpdateEventRequest] updateEventRequest (required):
  Future<Response> updateEventWithHttpInfo(String id, UpdateEventRequest updateEventRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/api/v1/training/events/{id}'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = updateEventRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [UpdateEventRequest] updateEventRequest (required):
  Future<EventResponse?> updateEvent(String id, UpdateEventRequest updateEventRequest, { Future<void>? abortTrigger, }) async {
    final response = await updateEventWithHttpInfo(id, updateEventRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'EventResponse',) as EventResponse;
    
    }
    return null;
  }
}
