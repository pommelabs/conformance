#import "ViewController.h"
#import <MapKit/MapKit.h>
#import <CoreLocation/CoreLocation.h>

// The Ferry Building, San Francisco: where routes go when a search finds
// nothing.
static const CLLocationCoordinate2D kFerryBuilding = {37.7955, -122.3937};

@interface ViewController () <MKMapViewDelegate>
@property (nonatomic, strong) MKMapView *mapView;
@property (nonatomic, strong) UILabel *status;
@property (nonatomic, strong) CLLocationManager *locationManager;
@property (nonatomic, strong) CLGeocoder *geocoder;
@property (nonatomic, strong) MKMapItem *destination;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];

    UISegmentedControl *types = [[UISegmentedControl alloc] initWithItems:@[@"Map", @"Satellite", @"Hybrid"]];
    types.selectedSegmentIndex = 0;
    [types addTarget:self action:@selector(changeType:) forControlEvents:UIControlEventValueChanged];
    self.navigationItem.titleView = types;
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Find" style:UIBarButtonItemStylePlain target:self action:@selector(find)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Route" style:UIBarButtonItemStylePlain target:self action:@selector(route)];

    self.mapView = [[MKMapView alloc] initWithFrame:self.view.bounds];
    self.mapView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.mapView.delegate = self;
    self.mapView.showsUserLocation = YES;
    self.mapView.region = MKCoordinateRegionMake(CLLocationCoordinate2DMake(37.6, -122.2), MKCoordinateSpanMake(0.8, 0.8));
    [self.view addSubview:self.mapView];

    self.status = [[UILabel alloc] initWithFrame:CGRectMake(16, self.view.bounds.size.height - 120, self.view.bounds.size.width - 32, 44)];
    self.status.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
    self.status.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.9];
    self.status.layer.cornerRadius = 10;
    self.status.layer.masksToBounds = YES;
    self.status.textAlignment = NSTextAlignmentCenter;
    self.status.font = [UIFont systemFontOfSize:15];
    self.status.text = @"Tap Find or Route";
    [self.view addSubview:self.status];

    self.locationManager = [[CLLocationManager alloc] init];
    [self.locationManager requestWhenInUseAuthorization];
    self.geocoder = [[CLGeocoder alloc] init];
}

- (void)changeType:(UISegmentedControl *)sender {
    MKMapType types[] = {MKMapTypeStandard, MKMapTypeSatellite, MKMapTypeHybrid};
    self.mapView.mapType = types[sender.selectedSegmentIndex];
}

// Finds the Ferry Building, and names the place the device is near.
- (void)find {
    self.status.text = @"Searching…";
    MKLocalSearchRequest *request = [[MKLocalSearchRequest alloc] init];
    request.naturalLanguageQuery = @"Ferry Building, San Francisco";
    request.region = self.mapView.region;
    MKLocalSearch *search = [[MKLocalSearch alloc] initWithRequest:request];
    [search startWithCompletionHandler:^(MKLocalSearchResponse *response, NSError *error) {
        MKMapItem *item = response.mapItems.firstObject;
        if (!item) {
            self.status.text = [NSString stringWithFormat:@"Search failed: %ld", (long)error.code];
            return;
        }
        self.destination = item;
        MKPointAnnotation *pin = [[MKPointAnnotation alloc] init];
        pin.coordinate = item.placemark.coordinate;
        pin.title = item.name;
        pin.subtitle = item.placemark.locality;
        [self.mapView addAnnotation:pin];
        self.status.text = [NSString stringWithFormat:@"Found %@", item.name];
        [self nameUserLocation];
    }];
}

- (void)nameUserLocation {
    CLLocation *here = self.mapView.userLocation.location;
    if (!here) {
        return;
    }
    [self.geocoder reverseGeocodeLocation:here completionHandler:^(NSArray<CLPlacemark *> *placemarks, NSError *error) {
        CLPlacemark *place = placemarks.firstObject;
        if (place) {
            self.status.text = [NSString stringWithFormat:@"%@ · you're in %@", self.status.text, place.locality];
        }
    }];
}

// Drives from the device's location to what Find found.
- (void)route {
    self.status.text = @"Routing…";
    MKDirectionsRequest *request = [[MKDirectionsRequest alloc] init];
    request.source = [MKMapItem mapItemForCurrentLocation];
    MKMapItem *to = self.destination;
    if (!to) {
        MKPlacemark *placemark = [[MKPlacemark alloc] initWithCoordinate:kFerryBuilding addressDictionary:nil];
        to = [[MKMapItem alloc] initWithPlacemark:placemark];
    }
    request.destination = to;
    request.transportType = MKDirectionsTransportTypeAutomobile;
    MKDirections *directions = [[MKDirections alloc] initWithRequest:request];
    [directions calculateDirectionsWithCompletionHandler:^(MKDirectionsResponse *response, NSError *error) {
        MKRoute *route = response.routes.firstObject;
        if (!route) {
            self.status.text = [NSString stringWithFormat:@"No route: %ld", (long)error.code];
            return;
        }
        [self.mapView removeOverlays:self.mapView.overlays];
        [self.mapView addOverlay:route.polyline level:MKOverlayLevelAboveRoads];
        [self.mapView addOverlay:[MKCircle circleWithCenterCoordinate:to.placemark.coordinate radius:400]];
        MKMapRect r = route.polyline.boundingMapRect;
        [self.mapView setVisibleMapRect:MKMapRectInset(r, -r.size.width * 0.15, -r.size.height * 0.15) animated:YES];
        self.status.text = [NSString stringWithFormat:@"%.1f km, %.0f min, %lu steps",
                            route.distance / 1000.0, route.expectedTravelTime / 60.0,
                            (unsigned long)route.steps.count];
    }];
}

- (MKOverlayRenderer *)mapView:(MKMapView *)mapView rendererForOverlay:(id<MKOverlay>)overlay {
    if ([overlay isKindOfClass:[MKPolyline class]]) {
        MKPolylineRenderer *line = [[MKPolylineRenderer alloc] initWithPolyline:overlay];
        line.strokeColor = [UIColor systemBlueColor];
        line.lineWidth = 6;
        return line;
    }
    MKCircleRenderer *circle = [[MKCircleRenderer alloc] initWithCircle:overlay];
    circle.fillColor = [[UIColor orangeColor] colorWithAlphaComponent:0.3];
    circle.strokeColor = [UIColor orangeColor];
    circle.lineWidth = 2;
    return circle;
}

@end
