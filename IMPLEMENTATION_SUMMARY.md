# Implementation Summary

## Overview
This document summarizes the changes made to complete the crypot price display application and address the identified issues.

## Issues Identified and Fixed

### 1. Spell issue `falg` instead of `flag`

### 2. Search Functionality Not Working
- Added `filteredDatas()` property to `ListViewModel`
- Implemented `filteredDatas()` method that filters items based on token name (case-insensitive)
- Added `didSet` observer on `searchText` to trigger filtering

### 3. EUR Price Display Not Implemented
- Created `CryptoPriceModel` unified model that can represent both USD and USD+EUR prices
- Updated `ItemView` to display EUR prices when available
- Add AllPriceUseCase in  `ListViewModel`, and make a decision: choose between USD-only or USD + EUR.
- Added feature flag monitor code to automatically refetch data when the flag changes

### 4. Detail View Not Implemented
- Created `CryptoDetailView` SwiftUI view that displays:
- Implemented navigation using `NavigationLink` in the list view
- Detail view automatically shows EUR price if available in the `CryptoPriceModel`

## Feature Improvements

### 1. Unified Price Model
Created `CryptoPriceModel` as a unified model that:
- Can be initialized from both `USDPrice.Price` and `AllPrice.Price`
- Has optional `eur` property to handle both cases

### 2. Floder structure changs
- Split code in View layer and create ViewModel floder to collect all splited viewModels

### 3. SwiftUIListViewController Refactor
- Add Status enum to hold all status changes in ListViewModel, and reduce not necessary propertys modified by `@Published`.
- Add Loading & Error views in CryptoListView.
- Handle Error happened sutiation in ListViewModel.

### 4. TabBar item title disappear issue fix
- Remove top `NavigationView` layer in CryptoListView, because there's a NavigationViewContoller aleady.
- Add tabBarItem for each tab, and drop title value, instead of `.navigationTitle("xxx")` to handle title display in each view.

### 5. Multi-loading issue
When user get back to list view from detail page, loading indictor will show again.
- Add a modifer called `OnlyOnceTaskModifier`.
- Add new tool file under Utilities floder.

### 5. Program internationalization
- Add LocalizedString.swfit tool under Utilities floder to easy use `NSLocalizedString`.
- Config English strings
- Will support more language in the future.

### 6. Accessibility
- Add accessibility funciton for visually impaired people.
- Adapt dark 

### 7. Unit test
- Add `ListViewModelTests`, `AllPriceUseCaseTests`, `UsdPriceUseCaseTests`
- Change `ListViewModel` initial method to easy for UT, add a dependency injection entry point to ListViewModel.
  for testing, we can directly pass in a mock instance without rewriting the global singleton.

### 8. Push to remote repo
- Push it to remote with github platform.
- Link: `git@github.com:steven834826959/Crypto_test.git`