#!/usr/bin/env ruby
#    RubyRipperRemix - A secure ripper for Linux/BSD/OSX
#    Copyright (C) 2026  Masterisk-F
#
#    This file is part of RubyRipperRemix. RubyRipperRemix is free software: you can
#    redistribute it and/or modify it under the terms of the GNU General
#    Public License as published by the Free Software Foundation, either
#    version 3 of the License, or (at your option) any later version.
#
#    This program is distributed in the hope that it will be useful,
#    but WITHOUT ANY WARRANTY; without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#    GNU General Public License for more details.
#
#    You should have received a copy of the GNU General Public License
#    along with this program.  If not, see <http://www.gnu.org/licenses/>

require 'rubyripper/cli/cliDisc'

describe CliDisc do
  let(:out) {StringIO.new}
  let(:int) {double('CliGetInt').as_null_object}
  let(:bool) {double('CliGetBool').as_null_object}
  let(:string) {double('CliGetString').as_null_object}
  let(:prefs) {double('Preferences::Main').as_null_object}

  def setup_cli_disc
    CliDisc.new(out, int, bool, string, prefs)
  end

  context "When refreshing the disc" do
    it "should create a new Disc instance on refresh" do
      first_disc = double('Disc').as_null_object
      second_disc = double('Disc').as_null_object

      expect(Disc).to receive(:new).and_return(first_disc, second_disc)

      cli_disc = setup_cli_disc
      expect(cli_disc.cd).to eq(first_disc)

      expect(second_disc).to receive(:scan)
      cli_disc.send(:refreshDisc)
      expect(cli_disc.cd).to eq(second_disc)
    end
  end

  context "When displaying localized headings and prompts" do
    let(:cli_disc) { setup_cli_disc }

    before do
      allow(Disc).to receive(:new).and_return(double('Disc').as_null_object)
      allow(cli_disc).to receive(:discInfo).and_return({})
      allow(cli_disc).to receive(:trackInfo).and_return({})
    end

    it "should pass DISC INFO through gettext in showDiscInfo" do
      allow(cli_disc).to receive(:_).with("DISC INFO").and_return("INFO DISCO")
      cli_disc.send(:showDiscInfo)
      expect(out.string).to include("INFO DISCO")
    end

    it "should pass TRACK INFO through gettext in showTrackInfo" do
      allow(cli_disc).to receive(:_).with("TRACK INFO").and_return("INFO TRACCE")
      cli_disc.send(:showTrackInfo)
      expect(out.string).to include("INFO TRACCE")
    end

    it "should pass the main menu prompt through gettext" do
      allow(cli_disc).to receive(:_) {|text| "TR: #{text}"}
      expect(int).to receive(:get).with("TR: Please type the number of your choice", 99)
      cli_disc.send(:showMainMenu)
    end

    it "should pass the disc submenu prompt through gettext" do
      allow(cli_disc).to receive(:_) {|text| "TR: #{text}"}
      expect(int).to receive(:get).with("TR: Please type the number of the data you wish to change", 99)
      cli_disc.send(:showSubMenuDisc)
    end

    it "should pass the track submenu prompt through gettext" do
      allow(cli_disc).to receive(:_) {|text| "TR: #{text}"}
      expect(int).to receive(:get).with("TR: Please type the number of the data you wish to change", 99)
      cli_disc.send(:showSubMenuTracks)
    end
  end
end
