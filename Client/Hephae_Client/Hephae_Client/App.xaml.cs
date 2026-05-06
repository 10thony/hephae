namespace Hephae_Client
{
    public partial class App : Application
    {
        public App()
        {
            InitializeComponent();
        }

        protected override Window CreateWindow(IActivationState? activationState)
        {
            // FlyoutPage must be the window root — do not wrap it in NavigationPage (see FlyoutPage docs).
            return new Window(new Hephae.Client.UI.Generated.Pages.EntitiesPage());
        }
    }
}
